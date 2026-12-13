import Foundation
import Security
import UIKit

final class PreferenceManager {
    static let defaultApiBaseUrl = "https://qu-n-l-s1k1.onrender.com"

    private let defaults = UserDefaults.standard
    private let keychainService = "com.devicemonitor.ios.auth"
    private let keychainTokenAccount = "jwt_auth_token"

    private enum Keys {
        static let userEmail = "key_user_email"
        static let apiBaseUrl = "key_api_base_url"
        static let deviceUuid = "key_device_uuid"
        static let deviceId = "key_device_id"
        static let deviceName = "key_device_name"
        static let studentName = "key_student_name"
        static let studentId = "key_student_id"
        static let schoolName = "key_school_name"
        static let grade = "key_grade"
        static let className = "key_class_name"
        static let parentPhone = "key_parent_phone"
        static let isLinked = "key_is_linked"
        static let locationSharing = "key_location_sharing"
        static let heartbeatInterval = "key_heartbeat_interval"
        static let lastSyncTime = "key_last_sync_time"
        static let lastLatitude = "key_last_latitude"
        static let lastLongitude = "key_last_longitude"
        static let lastAccuracy = "key_last_accuracy"
    }

    var authToken: String? {
        get { readKeychain(account: keychainTokenAccount) }
        set {
            if let value = newValue, !value.isEmpty {
                saveKeychain(account: keychainTokenAccount, value: value)
            } else {
                deleteKeychain(account: keychainTokenAccount)
            }
        }
    }

    var userEmail: String? {
        get { defaults.string(forKey: Keys.userEmail) }
        set { defaults.set(newValue, forKey: Keys.userEmail) }
    }

    var apiBaseUrl: String {
        get {
            guard let saved = defaults.string(forKey: Keys.apiBaseUrl),
                  !saved.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
                return Self.defaultApiBaseUrl
            }
            return saved.trimmingCharacters(in: CharacterSet(charactersIn: "/"))
        }
        set {
            var trimmed = newValue.trimmingCharacters(in: .whitespacesAndNewlines)
            if !trimmed.isEmpty && !trimmed.hasPrefix("http://") && !trimmed.hasPrefix("https://") {
                trimmed = "https://\(trimmed)"
            }
            defaults.set(trimmed.trimmingCharacters(in: CharacterSet(charactersIn: "/")), forKey: Keys.apiBaseUrl)
        }
    }

    var deviceUuid: String {
        if let existing = defaults.string(forKey: Keys.deviceUuid), !existing.isEmpty {
            return existing
        }
        let generated = UUID().uuidString
        defaults.set(generated, forKey: Keys.deviceUuid)
        return generated
    }

    var deviceId: String? {
        get { defaults.string(forKey: Keys.deviceId) }
        set { defaults.set(newValue, forKey: Keys.deviceId) }
    }

    var deviceName: String {
        get { defaults.string(forKey: Keys.deviceName) ?? UIDevice.current.name }
        set { defaults.set(newValue, forKey: Keys.deviceName) }
    }

    var studentName: String {
        get { defaults.string(forKey: Keys.studentName) ?? "Học sinh iOS" }
        set { defaults.set(newValue, forKey: Keys.studentName) }
    }

    var studentId: String {
        get {
            if let existing = defaults.string(forKey: Keys.studentId), !existing.isEmpty {
                return existing
            }
            let generated = "HS\(Int.random(in: 1000...9999))"
            defaults.set(generated, forKey: Keys.studentId)
            return generated
        }
        set { defaults.set(newValue, forKey: Keys.studentId) }
    }

    var schoolName: String {
        get { defaults.string(forKey: Keys.schoolName) ?? "THPT Chuyên Lê Hồng Phong" }
        set { defaults.set(newValue, forKey: Keys.schoolName) }
    }

    var grade: String {
        get { defaults.string(forKey: Keys.grade) ?? "Khối 10" }
        set { defaults.set(newValue, forKey: Keys.grade) }
    }

    var className: String {
        get { defaults.string(forKey: Keys.className) ?? "10A1" }
        set { defaults.set(newValue, forKey: Keys.className) }
    }

    var parentPhone: String {
        get { defaults.string(forKey: Keys.parentPhone) ?? "0901234567" }
        set { defaults.set(newValue, forKey: Keys.parentPhone) }
    }

    var isLinked: Bool {
        get {
            if defaults.object(forKey: Keys.isLinked) != nil {
                return defaults.bool(forKey: Keys.isLinked)
            }
            return !(deviceId ?? "").isEmpty
        }
        set { defaults.set(newValue, forKey: Keys.isLinked) }
    }

    var isLocationSharingEnabled: Bool {
        get { defaults.bool(forKey: Keys.locationSharing) } // Default false
        set { defaults.set(newValue, forKey: Keys.locationSharing) }
    }

    var heartbeatIntervalSeconds: Int {
        get {
            let val = defaults.integer(forKey: Keys.heartbeatInterval)
            return val > 0 ? val : 30
        }
        set { defaults.set(newValue, forKey: Keys.heartbeatInterval) }
    }

    var lastSyncTime: Date? {
        get {
            let ts = defaults.double(forKey: Keys.lastSyncTime)
            return ts > 0 ? Date(timeIntervalSince1970: ts) : nil
        }
        set {
            defaults.set(newValue?.timeIntervalSince1970 ?? 0, forKey: Keys.lastSyncTime)
        }
    }

    var lastLatitude: Double? {
        defaults.object(forKey: Keys.lastLatitude) as? Double
    }

    var lastLongitude: Double? {
        defaults.object(forKey: Keys.lastLongitude) as? Double
    }

    var lastAccuracy: Float? {
        defaults.object(forKey: Keys.lastAccuracy) as? Float
    }

    func saveLastCoordinates(lat: Double, lng: Double, accuracy: Float) {
        defaults.set(lat, forKey: Keys.lastLatitude)
        defaults.set(lng, forKey: Keys.lastLongitude)
        defaults.set(accuracy, forKey: Keys.lastAccuracy)
    }

    func clearAuth() {
        authToken = nil
        defaults.removeObject(forKey: Keys.userEmail)
        defaults.removeObject(forKey: Keys.deviceId)
        defaults.removeObject(forKey: Keys.isLinked)
    }

    // MARK: - Keychain Helpers
    private func saveKeychain(account: String, value: String) {
        guard let data = value.data(using: .utf8) else { return }
        deleteKeychain(account: account)
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: keychainService,
            kSecAttrAccount as String: account,
            kSecValueData as String: data
        ]
        SecItemAdd(query as CFDictionary, nil)
    }

    private func readKeychain(account: String) -> String? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: keychainService,
            kSecAttrAccount as String: account,
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne
        ]
        var result: AnyObject?
        let status = SecItemCopyMatching(query as CFDictionary, &result)
        guard status == errSecSuccess, let data = result as? Data else { return nil }
        return String(data: data, encoding: .utf8)
    }

    private func deleteKeychain(account: String) {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: keychainService,
            kSecAttrAccount as String: account
        ]
        SecItemDelete(query as CFDictionary)
    }
}
