import SwiftUI

@main
struct ThrillAnalyticsWatchApp: App {
    @StateObject private var recorder = RecordingSessionStore()

    var body: some Scene {
        WindowGroup {
            WatchContentView()
                .environmentObject(recorder)
        }
    }
}
