import SwiftUI

@main
struct ThrillAnalyticsApp: App {
    @StateObject private var phoneSyncManager = PhoneSessionSyncManager.shared

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(phoneSyncManager)
        }
    }
}
