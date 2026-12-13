import Foundation
import UIKit
import Network
import CoreLocation

struct BatteryInfo {
    let level: Int?
    let isCharging: Bool?
}

enum BatteryCollector {
    @MainActor
    static func getBatteryInfo() -> BatteryInfo {
        UIDevice.current.isBatteryMonitoringEnabled = true
        let rawLevel = UIDevice.current.batteryLevel
        let level: Int? = rawLevel >= 0 ? Int((rawLevel * 100).rounded()) : nil
        let state = UIDevice.current.batteryState
        let isCharging: Bool? = (state == .charging || state == .full) ? true : (state == .unplugged ? false : nil)
        return BatteryInfo(level: level, isCharging: isCharging)
    }
}

final class NetworkCollector: ObservableObject, @unchecked Sendable {
    private let monitor = NWPathMonitor()
    private let queue = DispatchQueue(label: "com.devicemonitor.network")
    private let lock = NSLock()
    private var _currentType: String = "UNKNOWN"

    var currentType: String {
        lock.lock()
        defer { lock.unlock() }
        return _currentType
    }

    init() {
        monitor.pathUpdateHandler = { [weak self] path in
            let type: String
            if path.status != .satisfied {
                type = "NONE"
            } else if path.usesInterfaceType(.wifi) {
                type = "WIFI"
            } else if path.usesInterfaceType(.cellular) {
                type = "MOBILE"
            } else {
                type = "UNKNOWN"
            }
            guard let self = self else { return }
            self.lock.lock()
            self._currentType = type
            self.lock.unlock()
        }
        monitor.start(queue: queue)
    }

    deinit {
        monitor.cancel()
    }
}

struct CurrentLocationData: Sendable {
    let latitude: Double
    let longitude: Double
    let accuracy: Float
    let timestamp: String
}

final class LocationCollector: NSObject, CLLocationManagerDelegate, @unchecked Sendable {
    private let manager = CLLocationManager()
    private var continuation: CheckedContinuation<CurrentLocationData?, Never>?

    override init() {
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyBest
    }

    var hasPermission: Bool {
        let status = manager.authorizationStatus
        return status == .authorizedWhenInUse || status == .authorizedAlways
    }

    func requestPermissions() {
        manager.requestWhenInUseAuthorization()
    }

    static func isValidLocation(latitude: Double, longitude: Double, accuracy: Float) -> Bool {
        return (-90.0...90.0).contains(latitude) &&
               (-180.0...180.0).contains(longitude) &&
               accuracy >= 0
    }

    static func formatUtcTimestamp(_ date: Date = Date()) -> String {
        let formatter = ISO8601DateFormatter()
        formatter.timeZone = TimeZone(secondsFromGMT: 0)
        formatter.formatOptions = [.withInternetDateTime]
        return formatter.string(from: date)
    }

    @MainActor
    func getCurrentLocation() async -> CurrentLocationData? {
        guard hasPermission else { return nil }

        if let last = manager.location,
           abs(last.timestamp.timeIntervalSinceNow) < 30,
           Self.isValidLocation(latitude: last.coordinate.latitude, longitude: last.coordinate.longitude, accuracy: Float(last.horizontalAccuracy)) {
            return CurrentLocationData(
                latitude: last.coordinate.latitude,
                longitude: last.coordinate.longitude,
                accuracy: Float(last.horizontalAccuracy),
                timestamp: Self.formatUtcTimestamp(last.timestamp)
            )
        }

        return await withCheckedContinuation { cont in
            self.continuation?.resume(returning: nil)
            self.continuation = cont
            manager.requestLocation()
        }
    }

    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let loc = locations.last else {
            continuation?.resume(returning: nil)
            continuation = nil
            return
        }
        let acc = Float(max(0, loc.horizontalAccuracy))
        if Self.isValidLocation(latitude: loc.coordinate.latitude, longitude: loc.coordinate.longitude, accuracy: acc) {
            continuation?.resume(returning: CurrentLocationData(
                latitude: loc.coordinate.latitude,
                longitude: loc.coordinate.longitude,
                accuracy: acc,
                timestamp: Self.formatUtcTimestamp(loc.timestamp)
            ))
        } else {
            continuation?.resume(returning: nil)
        }
        continuation = nil
    }

    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        continuation?.resume(returning: nil)
        continuation = nil
    }
}
