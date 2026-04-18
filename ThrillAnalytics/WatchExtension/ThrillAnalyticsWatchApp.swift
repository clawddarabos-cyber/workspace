import SwiftUI

@main
struct ThrillAnalyticsWatchApp: App {
    @StateObject private var recorder = RecordingSessionStore()
    @StateObject private var watchSyncManager = WatchSessionSyncManager.shared

    var body: some Scene {
        WindowGroup {
            WatchContentView()
                .environmentObject(recorder)
                .environmentObject(watchSyncManager)
        }
    }
}
