import SwiftUI
import MapKit
import CoreLocation

struct RouteMapView: View {
    let session: RideSession
    @State private var cameraPosition: MapCameraPosition

    init(session: RideSession) {
        self.session = session
        _cameraPosition = State(initialValue: Self.cameraPosition(for: session.routeCoordinates))
    }

    var body: some View {
        Map(position: $cameraPosition) {
            if session.routeCoordinates.count > 1 {
                MapPolyline(coordinates: session.routeCoordinates)
                    .stroke(.blue, lineWidth: 4)
            }

            if let start = session.startCoordinate {
                Marker("Start", coordinate: start)
                    .tint(.green)
            }

            if let end = session.endCoordinate {
                Marker("End", coordinate: end)
                    .tint(.red)
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    private static func cameraPosition(for coordinates: [CLLocationCoordinate2D]) -> MapCameraPosition {
        guard !coordinates.isEmpty else {
            return .automatic
        }

        let latitudes = coordinates.map(\.latitude)
        let longitudes = coordinates.map(\.longitude)

        let minLatitude = latitudes.min() ?? 0
        let maxLatitude = latitudes.max() ?? 0
        let minLongitude = longitudes.min() ?? 0
        let maxLongitude = longitudes.max() ?? 0

        let center = CLLocationCoordinate2D(
            latitude: (minLatitude + maxLatitude) / 2,
            longitude: (minLongitude + maxLongitude) / 2
        )

        let span = MKCoordinateSpan(
            latitudeDelta: max((maxLatitude - minLatitude) * 1.5, 0.01),
            longitudeDelta: max((maxLongitude - minLongitude) * 1.5, 0.01)
        )

        return .region(MKCoordinateRegion(center: center, span: span))
    }
}
