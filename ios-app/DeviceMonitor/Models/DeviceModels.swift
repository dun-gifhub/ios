import Foundation

struct LoginRequest: Codable, Sendable {
    let email: String
    let password: String
}

struct LoginResponse: Codable, Sendable {
    let success: Bool?
    let token: String?
    let accessToken: String?
    let access_token: String?
    let jwt: String?
    let message: String?
    let error: String?
    let user: UserInfo?
    let data: LoginData?

    func extractToken() -> String? {
        // Split the nil-coalescing chain into explicitly-typed sub-expressions so the
        // Swift type checker does not exceed its complexity budget under Release WMO.
        let topLevel: String? = token ?? accessToken ?? access_token ?? jwt
        let nested: String? = data?.token ?? data?.accessToken ?? data?.access_token ?? data?.jwt
        return topLevel ?? nested
    }
}

struct RegisterRequest: Codable, Sendable {
    let name: String
    let email: String
    let password: String
    let fullName: String
    let username: String

    init(name: String, email: String, password: String) {
        self.name = name
        self.email = email
        self.password = password
        self.fullName = name
        self.username = name
    }
}

struct RegisterResponse: Codable, Sendable {
    let success: Bool?
    let message: String?
    let error: String?
    let token: String?
    let accessToken: String?
    let access_token: String?
    let jwt: String?
    let user: UserInfo?
    let data: LoginData?

    func extractToken() -> String? {
        // Split the nil-coalescing chain into explicitly-typed sub-expressions so the
        // Swift type checker does not exceed its complexity budget under Release WMO.
        let topLevel: String? = token ?? accessToken ?? access_token ?? jwt
        let nested: String? = data?.token ?? data?.accessToken ?? data?.access_token ?? data?.jwt
        return topLevel ?? nested
    }
}

struct LoginData: Codable, Sendable {
    let token: String?
    let accessToken: String?
    let access_token: String?
    let jwt: String?
    let user: UserInfo?
}

struct UserInfo: Codable, Sendable {
    let id: String?
    let email: String?
    let name: String?
}

struct DeviceRegisterRequest: Codable, Sendable {
    let name: String
    let deviceUuid: String
    var platform: String = "iOS"
    let osVersion: String
    let appVersion: String
}

struct DeviceRegisterResponse: Codable, Sendable {
    let success: Bool?
    let message: String?
    let id: String?
    let device: DeviceData?
    let data: DeviceData?

    func extractDeviceId() -> String? {
        data?.id ?? device?.id ?? id
    }
}

struct DeviceData: Codable, Sendable {
    let id: String?
    let userId: String?
    let name: String?
    let deviceUuid: String?
    let studentName: String?
    let studentId: String?
    let schoolName: String?
    let grade: String?
    let className: String?
    let parentPhone: String?
    let platform: String?
    let osVersion: String?
    let appVersion: String?
    let status: String?
    let batteryLevel: Int?
    let charging: Bool?
    let networkType: String?
    let latitude: Double?
    let longitude: Double?
    let accuracy: Float?
    let lastSeen: String?
    let isUninstalled: Bool?
}

struct DeviceTelemetryReportRequest: Codable, Sendable {
    let deviceUuid: String
    let name: String
    let studentName: String?
    let studentId: String?
    let schoolName: String?
    let grade: String?
    let className: String?
    let parentPhone: String?
    var platform: String = "iOS"
    let latitude: Double?
    let longitude: Double?
    let accuracy: Float?
    let batteryLevel: Int?
    let charging: Bool?
    let networkType: String?
    var currentApp: String? = "Device Monitor iOS"
    var currentWebsite: String? = "qu-n-l-s1k1.onrender.com"
    var status: String = "ONLINE"
    var isUninstalled: Bool = false
    var isNoNetwork: Bool = false
}

struct DeviceTelemetryReportResponse: Codable, Sendable {
    let success: Bool?
    let message: String?
    let data: DeviceData?
}

struct DeviceListResponse: Codable, Sendable {
    let success: Bool?
    let devices: [DeviceData]?
    let data: [DeviceData]?

    func extractDevices() -> [DeviceData]? {
        data ?? devices
    }
}

struct HeartbeatRequest: Codable, Sendable {
    let batteryLevel: Int?
    let charging: Bool?
    let networkType: String
    let locationPermission: Bool
    let locationSharing: Bool
    var status: String = "ONLINE"
}

struct HeartbeatResponse: Codable, Sendable {
    let success: Bool?
    let message: String?
}

struct LocationUploadRequest: Codable, Sendable {
    let latitude: Double
    let longitude: Double
    let accuracy: Float
    let timestamp: String
}

struct LocationUploadResponse: Codable, Sendable {
    let success: Bool?
    let message: String?
}

enum DeviceConnectionStatus: String, Sendable {
    case online = "ONLINE"
    case offline = "OFFLINE"
    case idle = "IDLE"
    case syncing = "SYNCING"
}

struct TelemetryState: Sendable {
    var batteryLevel: Int? = nil
    var isCharging: Bool? = nil
    var networkType: String = "UNKNOWN"
    var locationPermissionGranted: Bool = false
    var locationSharingEnabled: Bool = false
    var latitude: Double? = nil
    var longitude: Double? = nil
    var accuracy: Float? = nil
    var locationTimestamp: String? = nil
    var currentApp: String = "Device Monitor iOS"
    var lastSyncTime: Date? = nil
    var syncStatus: DeviceConnectionStatus = .idle
    var lastError: String? = nil
}
