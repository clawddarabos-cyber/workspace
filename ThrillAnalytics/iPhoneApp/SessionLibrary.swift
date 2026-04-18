import Foundation

extension Notification.Name {
    static let didImportRideSession = Notification.Name("didImportRideSession")
}

@MainActor
final class SessionLibrary: ObservableObject {
    @Published private(set) var sessions: [RideSession] = []
    @Published private(set) var isUsingSampleData = false
    @Published private(set) var statusText: String?

    func refresh() {
        do {
            let loadedSessions = try SessionFileStore.loadAll().sorted { $0.startedAt > $1.startedAt }
            if loadedSessions.isEmpty {
                sessions = [.preview]
                isUsingSampleData = true
                statusText = "Showing sample data until the phone receives a transferred watch session."
            } else {
                sessions = loadedSessions
                isUsingSampleData = false
                statusText = "Loaded \(loadedSessions.count) saved session\(loadedSessions.count == 1 ? "" : "s")."
            }
        } catch {
            sessions = [.preview]
            isUsingSampleData = true
            statusText = "Failed to load saved sessions. Showing sample data instead."
        }
    }
}
