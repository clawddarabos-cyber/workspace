import Foundation
import Combine

@MainActor
final class RecordingSessionStore: ObservableObject {
    @Published private(set) var isRecording = false
    @Published private(set) var statusText = "Ready"

    func start() {
        isRecording = true
        statusText = "Recording telemetry"
    }

    func stop() {
        isRecording = false
        statusText = "Session saved locally"
    }
}
