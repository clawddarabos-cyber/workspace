import Foundation
import CoreLocation

extension RideSession {
    var chronologicalPoints: [TelemetryPoint] {
        points.sorted { $0.timestamp < $1.timestamp }
    }

    var routeCoordinates: [CLLocationCoordinate2D] {
        chronologicalPoints.compactMap { point in
            guard let latitude = point.latitude, let longitude = point.longitude else {
                return nil
            }

            return CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
        }
    }

    var locationSampleCount: Int {
        routeCoordinates.count
    }

    var maxAltitudeMeters: Double? {
        chronologicalPoints.compactMap(\.altitudeMeters).max()
    }

    var startCoordinate: CLLocationCoordinate2D? {
        routeCoordinates.first
    }

    var endCoordinate: CLLocationCoordinate2D? {
        routeCoordinates.last
    }
}
