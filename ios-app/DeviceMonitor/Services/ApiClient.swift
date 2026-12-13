import Foundation

enum ApiError: LocalizedError {
    case invalidURL
    case httpError(code: Int, message: String)
    case networkError(String)
    case decodingError(String)

    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Địa chỉ máy chủ API không hợp lệ."
        case .httpError(_, let message):
            return message
        case .networkError(let message):
            return message
        case .decodingError(let message):
            return "Lỗi xử lý dữ liệu phản hồi: \(message)"
        }
    }
}

final class ApiClient: @unchecked Sendable {
    private let prefs: PreferenceManager
    private let session: URLSession
    private let encoder = JSONEncoder()
    private let decoder = JSONDecoder()

    init(prefs: PreferenceManager) {
        self.prefs = prefs
        let config = URLSessionConfiguration.default
        config.timeoutIntervalForRequest = 60
        config.timeoutIntervalForResource = 60
        self.session = URLSession(configuration: config)
    }

    private func makeRequest(path: String, method: String, bodyData: Data? = nil) throws -> URLRequest {
        let base = prefs.apiBaseUrl.trimmingCharacters(in: CharacterSet(charactersIn: "/"))
        let cleanPath = path.hasPrefix("/") ? path : "/\(path)"
        guard let url = URL(string: "\(base)\(cleanPath)") else {
            throw ApiError.invalidURL
        }

        var request = URLRequest(url: url)
        request.httpMethod = method
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        if let token = prefs.authToken, !token.isEmpty {
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }
        request.httpBody = bodyData
        return request
    }

    private func perform<T: Decodable>(_ request: URLRequest, as type: T.Type) async throws -> (Int, T?) {
        do {
            let (data, response) = try await session.data(for: request)
            let statusCode = (response as? HTTPURLResponse)?.statusCode ?? 0

            if (200...299).contains(statusCode) {
                if data.isEmpty { return (statusCode, nil) }
                let decoded = try decoder.decode(T.self, from: data)
                return (statusCode, decoded)
            } else {
                let serverMessage = parseErrorMessage(from: data)
                throw ApiError.httpError(code: statusCode, message: serverMessage ?? defaultMessage(for: statusCode))
            }
        } catch let error as ApiError {
            throw error
        } catch let urlError as URLError {
            if urlError.code == .timedOut {
                throw ApiError.networkError("Máy chủ Render đang khởi động lại, vui lòng thử lại sau vài giây.")
            }
            throw ApiError.networkError("Mất kết nối mạng hoặc máy chủ không phản hồi.")
        } catch {
            throw ApiError.decodingError(error.localizedDescription)
        }
    }

    private func parseErrorMessage(from data: Data) -> String? {
        guard let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else {
            return nil
        }
        if let msg = json["message"] as? String, !msg.isEmpty { return msg }
        if let err = json["error"] as? String, !err.isEmpty { return err }
        return nil
    }

    private func defaultMessage(for code: Int) -> String {
        switch code {
        case 400: return "Dữ liệu không hợp lệ."
        case 401: return "Tài khoản hoặc mật khẩu không chính xác."
        case 403: return "Tài khoản bị từ chối truy cập."
        case 404: return "Không tìm thấy đường dẫn API trên máy chủ (404)."
        case 409: return "Email này đã được sử dụng. Vui lòng đăng nhập."
        case 422: return "Dữ liệu đăng ký không đúng định dạng."
        case 429: return "Quá nhiều yêu cầu. Vui lòng thử lại sau giây lát."
        case 500...599: return "Lỗi hệ thống máy chủ (\(code)). Vui lòng thử lại sau."
        default: return "Yêu cầu thất bại (Mã lỗi: \(code))."
        }
    }

    // MARK: - Auth
    func login(email: String, password: String) async throws -> String {
        let payload = try encoder.encode(LoginRequest(email: email.trimmingCharacters(in: .whitespaces), password: password))
        let paths = ["api/auth/login", "api/login"]

        var lastError: Error?
        for path in paths {
            do {
                let req = try makeRequest(path: path, method: "POST", bodyData: payload)
                let (_, res) = try await perform(req, as: LoginResponse.self)
                if let token = res?.extractToken(), !token.isEmpty {
                    prefs.authToken = token
                    prefs.userEmail = email.trimmingCharacters(in: .whitespaces)
                    return token
                }
                throw ApiError.httpError(code: 200, message: res?.message ?? res?.error ?? "Không nhận được mã xác thực từ máy chủ.")
            } catch ApiError.httpError(let code, _) where code == 404 {
                lastError = ApiError.httpError(code: 404, message: "Không tìm thấy endpoint đăng nhập.")
                continue
            } catch {
                throw error
            }
        }
        throw lastError ?? ApiError.networkError("Không thể đăng nhập.")
    }

    func register(name: String, email: String, password: String) async throws -> String {
        let trimmedName = name.trimmingCharacters(in: .whitespaces)
        let trimmedEmail = email.trimmingCharacters(in: .whitespaces)
        let payload = try encoder.encode(RegisterRequest(name: trimmedName, email: trimmedEmail, password: password))
        let paths = ["api/auth/register", "api/auth/signup", "api/register"]

        var lastError: Error?
        for path in paths {
            do {
                let req = try makeRequest(path: path, method: "POST", bodyData: payload)
                let (_, res) = try await perform(req, as: RegisterResponse.self)
                if res?.success == false {
                    throw ApiError.httpError(code: 400, message: res?.message ?? res?.error ?? "Đăng ký thất bại.")
                }
                if let token = res?.extractToken(), !token.isEmpty {
                    prefs.authToken = token
                    prefs.userEmail = trimmedEmail
                    return token
                }
                // Fallback immediate login after successful registration
                return try await login(email: trimmedEmail, password: password)
            } catch ApiError.httpError(let code, _) where code == 404 {
                lastError = ApiError.httpError(code: 404, message: "Không tìm thấy endpoint đăng ký.")
                continue
            } catch {
                throw error
            }
        }
        throw lastError ?? ApiError.networkError("Không thể đăng ký.")
    }

    // MARK: - Devices & Telemetry
    func reportTelemetry(_ body: DeviceTelemetryReportRequest) async throws -> DeviceData? {
        let payload = try encoder.encode(body)
        let req = try makeRequest(path: "api/devices/report", method: "POST", bodyData: payload)
        let (_, res) = try await perform(req, as: DeviceTelemetryReportResponse.self)
        return res?.data
    }

    func registerDevice(_ body: DeviceRegisterRequest) async throws -> String {
        let payload = try encoder.encode(body)
        let req = try makeRequest(path: "api/devices", method: "POST", bodyData: payload)
        let (_, res) = try await perform(req, as: DeviceRegisterResponse.self)
        if let id = res?.extractDeviceId(), !id.isEmpty {
            prefs.deviceId = id
            prefs.isLinked = true
            return id
        }
        throw ApiError.httpError(code: 200, message: "Đăng ký thành công nhưng thiếu Device ID.")
    }

    func getDevices() async throws -> [DeviceData] {
        let req = try makeRequest(path: "api/devices", method: "GET")
        let (_, res) = try await perform(req, as: DeviceListResponse.self)
        return res?.extractDevices() ?? []
    }

    func sendHeartbeat(deviceId: String, body: HeartbeatRequest) async throws {
        let payload = try encoder.encode(body)
        let req = try makeRequest(path: "api/devices/\(deviceId)/heartbeat", method: "POST", bodyData: payload)
        _ = try await perform(req, as: HeartbeatResponse.self)
    }

    func sendLocation(deviceId: String, body: LocationUploadRequest) async throws {
        let payload = try encoder.encode(body)
        let req = try makeRequest(path: "api/devices/\(deviceId)/location", method: "POST", bodyData: payload)
        _ = try await perform(req, as: LocationUploadResponse.self)
    }
}
