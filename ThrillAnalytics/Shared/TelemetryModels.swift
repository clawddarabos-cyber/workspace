import Foundation

struct TelemetryPoint: Codable, Identifiable, Hashable {
    let id: UUID
    let timestamp: Date
    let latitude: Double?
    let longitude: Double?
    let altitudeMeters: Double?
    let speedMetersPerSecond: Double?
    let horizontalAccuracyMeters: Double?
    let verticalAccuracyMeters: Double?
    let estimatedGs: Double?
}

struct RideSession: Codable, Identifiable, Hashable {
    let id: UUID
    var title: String
    var startedAt: Date
    var endedAt: Date?
    var points: [TelemetryPoint]

    var duration: TimeInterval {
        (endedAt ?? Date()).timeIntervalSince(startedAt)
    }

    var peakSpeedMetersPerSecond: Double {
        points.compactMap(\.speedMetersPerSecond).max() ?? 0
    }

    var peakEstimatedGs: Double {
        points.compactMap(\.estimatedGs).max() ?? 0
    }
}

extension RideSession {
    static let preview: RideSession = {
        let start = Date().addingTimeInterval(-72)
        return RideSession(
            id: UUID(),
            title: "Sample Ride",
            startedAt: start,
            endedAt: start.addingTimeInterval(68),
            points: [
                TelemetryPoint(
                    id: UUID(),
                    timestamp: start,
                    latitude: 28.4187,
                    longitude: -81.5812,
                    altitudeMeters: 31.4,
                    speedMetersPerSecond: 4.8,
                    horizontalAccuracyMeters: 6.0,
                    verticalAccuracyMeters: 8.0,
                    estimatedGs: 1.1
                ),
                TelemetryPoint(
                    id: UUID(),
                    timestamp: start.addingTimeInterval(16),
                    latitude: 28.4189,
                    longitude: -81.5810,
                    altitudeMeters: 48.7,
                    speedMetersPerSecond: 22.9,
                    horizontalAccuracyMeters: 5.3,
                    verticalAccuracyMeters: 7.1,
                    estimatedGs: 2.8
                ),
                TelemetryPoint(
                    id: UUID(),
                    timestamp: start.addingTimeInterval(42),
                    latitude: 28.4191,
                    longitude: -81.5808,
                    altitudeMeters: 22.3,
                    speedMetersPerSecond: 18.1,
                    horizontalAccuracyMeters: 5.1,
                    verticalAccuracyMeters: 7.5,
                    estimatedGs: 3.4
                )
            ]
        )
    }()
}
