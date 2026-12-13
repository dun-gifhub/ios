import Foundation
import SwiftUI
import UIKit

enum AppScreen {
    case login
    case linkDevice
    case dashboard
}

private final class SyncScheduler: @unchecked Sendable {
    private let lock = NSLock()
    private var timer: Timer?

    @MainActor
    func start(interval: TimeInterval, onTick: @escaping @Sendable () -> Void) {
        stop()
        let t = Timer.scheduledTimer(withTimeInterval: interval, repeats: true) { _ in
            onTick()
        }
        lock.lock()
        timer = t
        lock.unlock()
    }

    func stop() {
        lock.lock()
        timer?.invalidate()
        timer = nil
        lock.unlock()
    }

    deinit {
        stop()
    }
}

@MainActor
final class MainViewModel: ObservableObject {
    let prefs = PreferenceManager()
    private let api: ApiClient
    private let networkCollector = NetworkCollector()
    private let locationCollector = LocationCollector()
    private let syncScheduler = SyncScheduler()

    @Published var currentScreen: AppScreen = .login
    @Published var selectedTab: Int = 0
    @Published var isLoading: Bool = false
    @Published var isSyncingNow: Bool = false
    @Published var errorMessage: String? = nil
    @Published var successMessage: String? = nil

    @Published var userEmail: String = ""
    @Published var deviceName: String = ""
    @Published var deviceId: String = ""
    @Published var deviceUuid: String = ""
    @Published var studentName: String = ""
    @Published var studentId: String = ""
    @Published var schoolName: String = ""
    @Published var grade: String = ""
    @Published var className: String = ""
    @Published var parentPhone: String = ""
    @Published var isLinked: Bool = false
    @Published var apiBaseUrl: String = ""
    @Published var isLocationSharingEnabled: Bool = false

    @Published var telemetry = TelemetryState()

    private var consecutiveFailures = 0

    init() {
        self.api = ApiClient(prefs: prefs)
        if prefs.deviceName == "iPhone" {
            prefs.deviceName = UIDevice.current.name
        }

        if prefs.isLinked || (!(prefs.authToken ?? "").isEmpty && !(prefs.deviceId ?? "").isEmpty) {
            currentScreen = .dashboard
        } else if !(prefs.authToken ?? "").isEmpty {
            currentScreen = .linkDevice
        } else {
            currentScreen = .login
        }

        refreshState()
        locationCollector.requestPermissions()

        if currentScreen == .dashboard {
            startPeriodicSync()
            Task { await syncNow() }
        }
    }

    func refreshState() {
        userEmail = prefs.userEmail ?? ""
        deviceName = prefs.deviceName
        deviceId = prefs.deviceId ?? ""
        deviceUuid = prefs.deviceUuid
        studentName = prefs.studentName
        studentId = prefs.studentId
        schoolName = prefs.schoolName
        grade = prefs.grade
        className = prefs.className
        parentPhone = prefs.parentPhone
        isLinked = prefs.isLinked
        apiBaseUrl = prefs.apiBaseUrl
        isLocationSharingEnabled = prefs.isLocationSharingEnabled

        updateTelemetrySnapshot()
    }

    func updateTelemetrySnapshot() {
        let battery = BatteryCollector.getBatteryInfo()
        telemetry.batteryLevel = battery.level
        telemetry.isCharging = battery.isCharging
        telemetry.networkType = networkCollector.currentType
        telemetry.locationPermissionGranted = locationCollector.hasPermission
        telemetry.locationSharingEnabled = prefs.isLocationSharingEnabled
        telemetry.latitude = telemetry.latitude ?? prefs.lastLatitude
        telemetry.longitude = telemetry.longitude ?? prefs.lastLongitude
        telemetry.accuracy = telemetry.accuracy ?? prefs.lastAccuracy
        telemetry.lastSyncTime = telemetry.lastSyncTime ?? prefs.lastSyncTime
    }

    func clearMessages() {
        errorMessage = nil
        successMessage = nil
    }

    // MARK: - Auth Flows
    func login(email: String, password: String, customBaseUrl: String?) {
        let cleanEmail = email.trimmingCharacters(in: .whitespaces)
        guard !cleanEmail.isEmpty && !password.isEmpty else {
            errorMessage = "Vui lòng nhập đầy đủ Email và Mật khẩu."
            return
        }
        if let url = customBaseUrl, !url.trimmingCharacters(in: .whitespaces).isEmpty {
            prefs.apiBaseUrl = url
        }

        Task {
            isLoading = true
            clearMessages()
            do {
                _ = try await api.login(email: cleanEmail, password: password)
                try? await syncDeviceRegistration()
                refreshState()
                currentScreen = (prefs.isLinked || !(prefs.deviceId ?? "").isEmpty) ? .dashboard : .linkDevice
                if currentScreen == .dashboard {
                    startPeriodicSync()
                    await syncNow()
                }
            } catch {
                errorMessage = error.localizedDescription
            }
            isLoading = false
        }
    }

    func register(name: String, email: String, password: String, confirmPassword: String, customBaseUrl: String?) {
        let cleanName = name.trimmingCharacters(in: .whitespaces)
        let cleanEmail = email.trimmingCharacters(in: .whitespaces)
        guard !cleanName.isEmpty else {
            errorMessage = "Vui lòng nhập họ và tên."
            return
        }
        guard !cleanEmail.isEmpty && cleanEmail.contains("@") else {
            errorMessage = "Vui lòng nhập địa chỉ Email hợp lệ."
            return
        }
        guard password.count >= 6 else {
            errorMessage = "Mật khẩu phải có ít nhất 6 ký tự."
            return
        }
        guard password == confirmPassword else {
            errorMessage = "Mật khẩu xác nhận không trùng khớp."
            return
        }
        if let url = customBaseUrl, !url.trimmingCharacters(in: .whitespaces).isEmpty {
            prefs.apiBaseUrl = url
        }

        Task {
            isLoading = true
            clearMessages()
            do {
                _ = try await api.register(name: cleanName, email: cleanEmail, password: password)
                try? await syncDeviceRegistration()
                refreshState()
                currentScreen = (prefs.isLinked || !(prefs.deviceId ?? "").isEmpty) ? .dashboard : .linkDevice
                successMessage = "Đăng ký tài khoản và gửi lên Web thành công!"
                if currentScreen == .dashboard {
                    startPeriodicSync()
                    await syncNow()
                }
            } catch {
                errorMessage = error.localizedDescription
            }
            isLoading = false
        }
    }

    func connectQuickTracker(
        studentName: String,
        studentId: String,
        schoolName: String,
        grade: String,
        className: String,
        parentPhone: String,
        deviceName: String,
        customBaseUrl: String?
    ) {
        if let url = customBaseUrl, !url.trimmingCharacters(in: .whitespaces).isEmpty {
            prefs.apiBaseUrl = url
        }
        prefs.studentName = studentName.trimmingCharacters(in: .whitespaces).isEmpty ? "Học sinh iOS" : studentName.trimmingCharacters(in: .whitespaces)
        if !studentId.trimmingCharacters(in: .whitespaces).isEmpty {
            prefs.studentId = studentId.trimmingCharacters(in: .whitespaces)
        }
        prefs.schoolName = schoolName.trimmingCharacters(in: .whitespaces).isEmpty ? "THPT Chuyên Lê Hồng Phong" : schoolName.trimmingCharacters(in: .whitespaces)
        prefs.grade = grade.trimmingCharacters(in: .whitespaces).isEmpty ? "Khối 10" : grade.trimmingCharacters(in: .whitespaces)
        prefs.className = className.trimmingCharacters(in: .whitespaces).isEmpty ? "10A1" : className.trimmingCharacters(in: .whitespaces)
        prefs.parentPhone = parentPhone.trimmingCharacters(in: .whitespaces)
        prefs.deviceName = deviceName.trimmingCharacters(in: .whitespaces).isEmpty ? UIDevice.current.name : deviceName.trimmingCharacters(in: .whitespaces)

        Task {
            isLoading = true
            clearMessages()
            let ok = await reportTelemetry()
            prefs.isLinked = true
            refreshState()
            currentScreen = .dashboard
            startPeriodicSync()
            if ok {
                successMessage = "Đã đồng bộ trực tiếp với máy chủ Render!"
            }
            isLoading = false
        }
    }

    func registerDevice(name: String, studentName: String, schoolName: String, className: String, parentPhone: String) {
        prefs.deviceName = name.trimmingCharacters(in: .whitespaces).isEmpty ? UIDevice.current.name : name.trimmingCharacters(in: .whitespaces)
        if !studentName.isEmpty { prefs.studentName = studentName.trimmingCharacters(in: .whitespaces) }
        if !schoolName.isEmpty { prefs.schoolName = schoolName.trimmingCharacters(in: .whitespaces) }
        if !className.isEmpty { prefs.className = className.trimmingCharacters(in: .whitespaces) }
        if !parentPhone.isEmpty { prefs.parentPhone = parentPhone.trimmingCharacters(in: .whitespaces) }

        Task {
            isLoading = true
            clearMessages()
            if await reportTelemetry() {
                prefs.isLinked = true
                refreshState()
                currentScreen = .dashboard
                startPeriodicSync()
                successMessage = "Thiết bị đã được liên kết thành công!"
            } else {
                do {
                    let appVersion = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0.0"
                    _ = try await api.registerDevice(DeviceRegisterRequest(
                        name: prefs.deviceName,
                        deviceUuid: prefs.deviceUuid,
                        platform: "iOS",
                        osVersion: UIDevice.current.systemVersion,
                        appVersion: appVersion
                    ))
                    refreshState()
                    currentScreen = .dashboard
                    startPeriodicSync()
                    successMessage = "Thiết bị đã được liên kết thành công!"
                } catch {
                    errorMessage = error.localizedDescription
                }
            }
            isLoading = false
        }
    }

    // MARK: - Sync & Telemetry
    private func syncDeviceRegistration() async throws {
        if await reportTelemetry() {
            prefs.isLinked = true
            return
        }
        let devices = try await api.getDevices()
        if let matched = devices.first(where: { $0.deviceUuid == prefs.deviceUuid }), let id = matched.id {
            prefs.deviceId = id
            prefs.isLinked = true
        }
    }

    func setLocationSharing(_ enabled: Bool) {
        if enabled && !locationCollector.hasPermission {
            locationCollector.requestPermissions()
        }
        prefs.isLocationSharingEnabled = enabled
        isLocationSharingEnabled = enabled
        updateTelemetrySnapshot()
        Task { await syncNow() }
    }

    func updateStudentProfile(
        studentName: String,
        studentId: String,
        schoolName: String,
        grade: String,
        className: String,
        parentPhone: String,
        deviceName: String
    ) {
        prefs.studentName = studentName.trimmingCharacters(in: .whitespaces)
        prefs.studentId = studentId.trimmingCharacters(in: .whitespaces)
        prefs.schoolName = schoolName.trimmingCharacters(in: .whitespaces)
        prefs.grade = grade.trimmingCharacters(in: .whitespaces)
        prefs.className = className.trimmingCharacters(in: .whitespaces)
        prefs.parentPhone = parentPhone.trimmingCharacters(in: .whitespaces)
        prefs.deviceName = deviceName.trimmingCharacters(in: .whitespaces)
        refreshState()
        Task { await syncNow() }
    }

    func syncNow() async {
        guard !isSyncingNow else { return }
        isSyncingNow = true
        let ok = await reportTelemetry()
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm:ss"
        if ok {
            successMessage = "Đã đồng bộ lên máy chủ Render lúc \(formatter.string(from: Date()))"
            errorMessage = nil
        } else {
            errorMessage = telemetry.lastError ?? "Đồng bộ thất bại. Kiểm tra kết nối mạng."
        }
        isSyncingNow = false
    }

    @discardableResult
    private func reportTelemetry() async -> Bool {
        let battery = BatteryCollector.getBatteryInfo()
        let network = networkCollector.currentType
        let hasLocPerm = locationCollector.hasPermission
        let locSharing = prefs.isLocationSharingEnabled

        telemetry.syncStatus = .syncing

        let location = (locSharing && hasLocPerm) ? await locationCollector.getCurrentLocation() : nil

        let request = DeviceTelemetryReportRequest(
            deviceUuid: prefs.deviceUuid,
            name: prefs.deviceName,
            studentName: prefs.studentName,
            studentId: prefs.studentId,
            schoolName: prefs.schoolName,
            grade: prefs.grade,
            className: prefs.className,
            parentPhone: prefs.parentPhone,
            platform: "iOS",
            latitude: location?.latitude ?? prefs.lastLatitude,
            longitude: location?.longitude ?? prefs.lastLongitude,
            accuracy: location?.accuracy ?? prefs.lastAccuracy,
            batteryLevel: battery.level,
            charging: battery.isCharging,
            networkType: network,
            currentApp: "Device Monitor iOS",
            currentWebsite: "qu-n-l-s1k1.onrender.com",
            status: "ONLINE",
            isUninstalled: false,
            isNoNetwork: network == "NONE"
        )

        do {
            let devData = try await api.reportTelemetry(request)
            consecutiveFailures = 0
            let now = Date()
            prefs.lastSyncTime = now
            prefs.isLinked = true
            if let id = devData?.id, !id.isEmpty {
                prefs.deviceId = id
                deviceId = id
            }
            if let loc = location {
                prefs.saveLastCoordinates(lat: loc.latitude, lng: loc.longitude, accuracy: loc.accuracy)
            }

            telemetry.batteryLevel = battery.level
            telemetry.isCharging = battery.isCharging
            telemetry.networkType = network
            telemetry.locationPermissionGranted = hasLocPerm
            telemetry.locationSharingEnabled = locSharing
            telemetry.latitude = location?.latitude ?? prefs.lastLatitude
            telemetry.longitude = location?.longitude ?? prefs.lastLongitude
            telemetry.accuracy = location?.accuracy ?? prefs.lastAccuracy
            telemetry.locationTimestamp = location?.timestamp ?? telemetry.locationTimestamp
            telemetry.lastSyncTime = now
            telemetry.syncStatus = .online
            telemetry.lastError = nil

            // Secondary endpoints when authenticated
            if !(prefs.authToken ?? "").isEmpty, let devId = prefs.deviceId, !devId.isEmpty {
                try? await api.sendHeartbeat(deviceId: devId, body: HeartbeatRequest(
                    batteryLevel: battery.level,
                    charging: battery.isCharging,
                    networkType: network,
                    locationPermission: hasLocPerm,
                    locationSharing: locSharing
                ))
                if let loc = location {
                    try? await api.sendLocation(deviceId: devId, body: LocationUploadRequest(
                        latitude: loc.latitude,
                        longitude: loc.longitude,
                        accuracy: loc.accuracy,
                        timestamp: loc.timestamp
                    ))
                }
            }
            return true
        } catch {
            consecutiveFailures += 1
            telemetry.syncStatus = .offline
            telemetry.lastError = error.localizedDescription
            return false
        }
    }

    func logout() {
        syncScheduler.stop()
        prefs.clearAuth()
        telemetry = TelemetryState(syncStatus: .idle)
        refreshState()
        currentScreen = .login
    }

    private func startPeriodicSync() {
        let interval = TimeInterval(max(10, prefs.heartbeatIntervalSeconds))
        syncScheduler.start(interval: interval) { [weak self] in
            Task { @MainActor [weak self] in
                await self?.reportTelemetry()
            }
        }
    }
}
