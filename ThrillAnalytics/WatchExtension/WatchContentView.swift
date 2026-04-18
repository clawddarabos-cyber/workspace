import SwiftUI

struct WatchContentView: View {
    @EnvironmentObject private var recorder: RecordingSessionStore

    var body: some View {
        VStack(spacing: 12) {
            Text("Thrill Analytics")
                .font(.headline)
                .multilineTextAlignment(.center)

            Text(recorder.statusText)
                .font(.footnote)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)

            Button(recorder.isRecording ? "Stop" : "Start") {
                recorder.isRecording ? recorder.stop() : recorder.start()
            }
            .buttonStyle(.borderedProminent)
        }
        .padding()
    }
}

#Preview {
    WatchContentView()
        .environmentObject(RecordingSessionStore())
}
