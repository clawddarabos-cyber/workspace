import Foundation
import Combine
import CoreLocation
import CoreMotion

@MainActor
final class RecordingSessionStore: NSObject, ObservableObject {
    @Published private(set) var isRecording = false
    @Published private(set) var statusText = "Ready"
    @Published private(set) var elapsedSeconds: TimeInterval = 0
    @Published private(set) var sampleCount = 0
    @Published private(set) var peakSpeedMetersPerSecond: Double = 0
    @Published private(set) var peakEstimatedGs: Double = 0
    @Published private(set) var lastSavedSessionURL: URL?

    private let locationManager = CLLocationManager()
    private let motionManager = CMMotionManager()

    private var elapsedTimer: Timer?
    private var activeSession: RideSession?
    private var lastLocation: CLLocation?
    private var latestEstimatedGs: Double?

    override init() {
        super.init()
        locationManager.delegate = self
        locationManager.desiredAccuracy = kCLLocationAccuracyBest
        locationManager.distanceFilter = kCLDistanceFilterNone
        locationManager.activityType = .fitness
    }

    func start() {
        guard !isRecording else { return }

        let startedAt = Date()
        activeSession = RideSession(
            id: UUID(),
            title: Self.sessionTitle(for: startedAt),
            startedAt: startedAt,
            endedAt: nil,
            points: []
        )

        isRecording = true
        statusText = "Starting sensors"
        elapsedSeconds = 0
        sampleCount = 0
        peakSpeedMetersPerSecond = 0
        peakEstimatedGs = 0
        lastSavedSessionURL = nil
        lastLocation = nil
        latestEstimatedGs = nil

        startElapsedTimer(from: startedAt)
        beginLocationUpdates()
        beginMotionUpdates()
    }

    func stop() {
        guard isRecording else { return }

        isRecording = false
        elapsedTimer?.invalidate()
        elapsedTimer = nil

        locationManager.stopUpdatingLocation()
        motionManager.stopDeviceMotionUpdates()
        motionManager.stopAccelerometerUpdates()

        guard var session = activeSession else {
            statusText = "Stopped"
            return
        }

        session.endedAt = Date()
        elapsedSeconds = session.duration

        do {
            let url = try save(session: session)
            lastSavedSessionURL = url
            statusText = "Saved \(session.points.count) samples"
        } catch {
            statusText = "Save failed"
        }

        activeSession = nil
    }

    private func startElapsedTimer(from startedAt: Date) {
        elapsedTimer?.invalidate()
        elapsedTimer = Timer.scheduledTimer(withTimeInterval: 0.5, repeats: true) { [weak self] _ in
            guard let self else { return }
            self.elapsedSeconds = Date().timeIntervalSince(startedAt)
        }
        RunLoop.main.add(elapsedTimer!, forMode: .common)
    }

    private func beginLocationUpdates() {
        switch locationManager.authorizationStatus {
        case .authorizedAlways, .authorizedWhenInUse:
            locationManager.startUpdatingLocation()
            if statusText == "Starting sensors" {
                statusText = motionManager.isDeviceMotionAvailable || motionManager.isAccelerometerAvailable
                    ? "Recording telemetry"
                    : "Recording location"
            }
        case .notDetermined:
            statusText = "Waiting for location access"
            locationManager.requestWhenInUseAuthorization()
        case .denied, .restricted:
            statusText = "Location access denied"
        @unknown default:
            statusText = "Location status unknown"
        }
    }

    private func beginMotionUpdates() {
        if motionManager.isDeviceMotionAvailable {
            motionManager.deviceMotionUpdateInterval = 0.1
            motionManager.startDeviceMotionUpdates(to: .main) { [weak self] motion, _ in
                guard let self, self.isRecording, let motion else { return }
                let estimatedGs = self.totalGs(from: motion)
                self.latestEstimatedGs = estimatedGs
                self.appendPoint(from: self.lastLocation, estimatedGs: estimatedGs, timestamp: Date())
            }
            return
        }

        if motionManager.isAccelerometerAvailable {
            motionManager.accelerometerUpdateInterval = 0.1
            motionManager.startAccelerometerUpdates(to: .main) { [weak self] accelerometerData, _ in
                guard let self, self.isRecording, let accelerometerData else { return }
                let acceleration = accelerometerData.acceleration
                let estimatedGs = sqrt(
                    (acceleration.x * acceleration.x) +
                    (acceleration.y * acceleration.y) +
                    (acceleration.z * acceleration.z)
                )
                self.latestEstimatedGs = estimatedGs
                self.appendPoint(from: self.lastLocation, estimatedGs: estimatedGs, timestamp: Date())
            }
            return
        }

        if statusText == "Starting sensors" {
            statusText = "Motion sensors unavailable"
        }
    }

    private func appendPoint(from location: CLLocation?, estimatedGs: Double?, timestamp: Date) {
        guard var session = activeSession else { return }

        let speed = location.flatMap { $0.speed >= 0 ? $0.speed : nil }
        let point = TelemetryPoint(
            id: UUID(),
            timestamp: timestamp,
            latitude: location?.coordinate.latitude,
            longitude: location?.coordinate.longitude,
            altitudeMeters: location?.altitude,
            speedMetersPerSecond: speed,
            horizontalAccuracyMeters: location?.horizontalAccuracy,
            verticalAccuracyMeters: location?.verticalAccuracy,
            estimatedGs: estimatedGs
        )

        session.points.append(point)
        activeSession = session
        sampleCount = session.points.count

        if let speed {
            peakSpeedMetersPerSecond = max(peakSpeedMetersPerSecond, speed)
        }

        if let estimatedGs {
            peakEstimatedGs = max(peakEstimatedGs, estimatedGs)
        }
    }

    private func totalGs(from motion: CMDeviceMotion) -> Double {
        let gravity = motion.gravity
        let user = motion.userAcceleration
        let totalX = gravity.x + user.x
        let totalY = gravity.y + user.y
        let totalZ = gravity.z + user.z

        return sqrt(
            (totalX * totalX) +
            (totalY * totalY) +
            (totalZ * totalZ)
        )
    }

    private func save(session: RideSession) throws -> URL {
        let directory = try sessionsDirectoryURL()
        let url = directory.appendingPathComponent("\(session.id.uuidString).json")

        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        encoder.dateEncodingStrategy = .millisecondsSince1970

        let data = try encoder.encode(session)
        try data.write(to: url, options: .atomic)
        return url
    }

    private func sessionsDirectoryURL() throws -> URL {
        let baseURL = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first ?? FileManager.default.temporaryDirectory
        let directory = baseURL.appendingPathComponent("Sessions", isDirectory: true)

        if !FileManager.default.fileExists(atPath: directory.path) {
            try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        }

        return directory
    }

    private static func sessionTitle(for date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return "Ride \(formatter.string(from: date))"
    }
}

extension RecordingSessionStore: CLLocationManagerDelegate {
    nonisolated func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        Task { @MainActor in
            guard self.isRecording else { return }
            self.beginLocationUpdates()
        }
    }

    nonisolated func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        Task { @MainActor in
            guard self.isRecording else { return }

            for location in locations {
                self.lastLocation = location
                self.appendPoint(from: location, estimatedGs: self.latestEstimatedGs, timestamp: location.timestamp)
            }
        }
    }

    nonisolated func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        Task { @MainActor in
            guard self.isRecording else { return }
            self.statusText = "Location error"
        }
    }
}
