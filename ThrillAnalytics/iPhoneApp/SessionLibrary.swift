import Foundation

@MainActor
final class SessionLibrary: ObservableObject {
    @Published private(set) var sessions: [RideSession] = []
    @Published private(set) var isUsingSampleData = false
    @Published private(set) var statusText: String?

    private let decoder: JSONDecoder = {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .millisecondsSince1970
        return decoder
    }()

    func refresh() {
        do {
            let loadedSessions = try loadSessionsFromDisk().sorted { $0.startedAt > $1.startedAt }
            if loadedSessions.isEmpty {
                sessions = [.preview]
                isUsingSampleData = true
                statusText = "Showing sample data until watch-to-phone sync is added."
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

    private func loadSessionsFromDisk() throws -> [RideSession] {
        guard let directory = sessionsDirectoryURL(), FileManager.default.fileExists(atPath: directory.path) else {
            return []
        }

        let fileURLs = try FileManager.default.contentsOfDirectory(
            at: directory,
            includingPropertiesForKeys: nil,
            options: [.skipsHiddenFiles]
        )
        .filter { $0.pathExtension.lowercased() == "json" }

        return try fileURLs.map { url in
            let data = try Data(contentsOf: url)
            return try decoder.decode(RideSession.self, from: data)
        }
    }

    private func sessionsDirectoryURL() -> URL? {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first?
            .appendingPathComponent("Sessions", isDirectory: true)
    }
}
