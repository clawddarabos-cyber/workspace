import SwiftUI
import Charts

struct SessionDetailView: View {
    let session: RideSession

    private var speedSamples: [(time: Date, value: Double)] {
        session.chronologicalPoints.compactMap { point in
            guard let speed = point.speedMetersPerSecond else { return nil }
            return (point.timestamp, speed * 3.6)
        }
    }

    private var gForceSamples: [(time: Date, value: Double)] {
        session.chronologicalPoints.compactMap { point in
            guard let estimatedGs = point.estimatedGs else { return nil }
            return (point.timestamp, estimatedGs)
        }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                summarySection

                if !speedSamples.isEmpty {
                    chartSection(
                        title: "Speed",
                        subtitle: "Kilometers per hour",
                        samples: speedSamples,
                        color: .blue
                    )
                }

                if !gForceSamples.isEmpty {
                    chartSection(
                        title: "Estimated g-force",
                        subtitle: "Approximate total g",
                        samples: gForceSamples,
                        color: .orange
                    )
                }

                mapSection
            }
            .padding()
        }
        .navigationTitle(session.title)
        .navigationBarTitleDisplayMode(.inline)
    }

    private var summarySection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(session.startedAt.formatted(date: .complete, time: .shortened))
                .font(.subheadline)
                .foregroundStyle(.secondary)

            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                summaryCard(title: "Duration", value: MetricFormatting.durationString(from: session.duration))
                summaryCard(title: "Peak speed", value: MetricFormatting.speedString(from: session.peakSpeedMetersPerSecond))
                summaryCard(title: "Peak g", value: MetricFormatting.gForceString(from: session.peakEstimatedGs))
                summaryCard(title: "Max altitude", value: altitudeText)
            }
        }
    }

    private var mapSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Route")
                .font(.headline)

            if session.routeCoordinates.count > 1 {
                RouteMapView(session: session)
                    .frame(height: 280)
            } else {
                ContentUnavailableView(
                    "No route data",
                    systemImage: "map",
                    description: Text("This session did not include enough GPS samples to draw a route.")
                )
            }
        }
    }

    private var altitudeText: String {
        guard let maxAltitudeMeters = session.maxAltitudeMeters else {
            return "Unavailable"
        }

        return String(format: "%.1f m", maxAltitudeMeters)
    }

    private func summaryCard(title: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
            Text(value)
                .font(.title3.weight(.semibold))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(Color.secondary.opacity(0.12), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    private func chartSection(title: String, subtitle: String, samples: [(time: Date, value: Double)], color: Color) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title)
                .font(.headline)
            Text(subtitle)
                .font(.subheadline)
                .foregroundStyle(.secondary)

            Chart(samples, id: \.time) { sample in
                LineMark(
                    x: .value("Time", sample.time),
                    y: .value(title, sample.value)
                )
                .interpolationMethod(.catmullRom)
                .foregroundStyle(color)
            }
            .frame(height: 220)
        }
    }
}
