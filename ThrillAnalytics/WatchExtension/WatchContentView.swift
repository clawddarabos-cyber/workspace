import SwiftUI

struct WatchContentView: View {
    @EnvironmentObject private var recorder: RecordingSessionStore

    var body: some View {
        ScrollView {
            VStack(spacing: 12) {
                Text("Thrill Analytics")
                    .font(.headline)
                    .multilineTextAlignment(.center)

                Text(recorder.statusText)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)

                Text(MetricFormatting.durationString(from: recorder.elapsedSeconds))
                    .font(.system(.title3, design: .rounded).monospacedDigit())

                VStack(alignment: .leading, spacing: 6) {
                    metricRow(title: "Samples", value: "\(recorder.sampleCount)")
                    metricRow(title: "Peak speed", value: MetricFormatting.speedString(from: recorder.peakSpeedMetersPerSecond))
                    metricRow(title: "Peak g", value: MetricFormatting.gForceString(from: recorder.peakEstimatedGs))
                }
                .frame(maxWidth: .infinity, alignment: .leading)

                Button(recorder.isRecording ? "Stop" : "Start") {
                    recorder.isRecording ? recorder.stop() : recorder.start()
                }
                .buttonStyle(.borderedProminent)
            }
            .padding()
        }
    }

    private func metricRow(title: String, value: String) -> some View {
        HStack {
            Text(title)
            Spacer()
            Text(value)
                .foregroundStyle(.secondary)
        }
        .font(.footnote)
    }
}

#Preview {
    WatchContentView()
        .environmentObject(RecordingSessionStore())
}
