import SwiftUI

struct ContentView: View {
    private let session = RideSession.preview

    var body: some View {
        NavigationStack {
            List {
                Section("Latest Session") {
                    VStack(alignment: .leading, spacing: 8) {
                        Text(session.title)
                            .font(.headline)
                        Text("Duration: \(MetricFormatting.durationString(from: session.duration))")
                        Text("Peak speed: \(MetricFormatting.speedString(from: session.peakSpeedMetersPerSecond))")
                        Text("Peak acceleration: \(MetricFormatting.gForceString(from: session.peakEstimatedGs))")
                    }
                    .padding(.vertical, 4)
                }

                Section("Planned v1") {
                    Text("Import recorded sessions from Apple Watch")
                    Text("Display ride charts for speed, elevation, and estimated g-force")
                    Text("Show a route map when GPS samples are available")
                }
            }
            .navigationTitle("Thrill Analytics")
        }
    }
}

#Preview {
    ContentView()
}
