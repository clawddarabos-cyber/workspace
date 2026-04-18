import SwiftUI

struct SessionListRow: View {
    let session: RideSession

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(session.title)
                .font(.headline)

            Text(session.startedAt.formatted(date: .abbreviated, time: .shortened))
                .font(.subheadline)
                .foregroundStyle(.secondary)

            HStack(spacing: 12) {
                statChip(title: "Duration", value: MetricFormatting.durationString(from: session.duration))
                statChip(title: "Peak speed", value: MetricFormatting.speedString(from: session.peakSpeedMetersPerSecond))
                statChip(title: "Peak g", value: MetricFormatting.gForceString(from: session.peakEstimatedGs))
            }

            if session.locationSampleCount > 1 {
                Label("Route available", systemImage: "map")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 6)
    }

    private func statChip(title: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
            Text(value)
                .font(.footnote.weight(.semibold))
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 8)
        .background(Color.secondary.opacity(0.12), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
    }
}
