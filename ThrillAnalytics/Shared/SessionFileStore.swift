import Foundation

enum SessionFileStore {
    static func sessionsDirectoryURL(fileManager: FileManager = .default) throws -> URL {
        let baseURL = fileManager.urls(for: .documentDirectory, in: .userDomainMask).first ?? fileManager.temporaryDirectory
        let directory = baseURL.appendingPathComponent("Sessions", isDirectory: true)

        if !fileManager.fileExists(atPath: directory.path) {
            try fileManager.createDirectory(at: directory, withIntermediateDirectories: true)
        }

        return directory
    }

    static func save(session: RideSession, fileManager: FileManager = .default) throws -> URL {
        let directory = try sessionsDirectoryURL(fileManager: fileManager)
        let url = directory.appendingPathComponent("\(session.id.uuidString).json")

        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        encoder.dateEncodingStrategy = .millisecondsSince1970

        let data = try encoder.encode(session)
        try data.write(to: url, options: .atomic)
        return url
    }

    static func loadAll(fileManager: FileManager = .default) throws -> [RideSession] {
        let directory = try sessionsDirectoryURL(fileManager: fileManager)
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .millisecondsSince1970

        let fileURLs = try fileManager.contentsOfDirectory(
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

    static func importTransferredFile(from sourceURL: URL, preferredFilename: String? = nil, fileManager: FileManager = .default) throws -> URL {
        let directory = try sessionsDirectoryURL(fileManager: fileManager)
        let filename = preferredFilename ?? sourceURL.lastPathComponent
        let destinationURL = directory.appendingPathComponent(filename)

        if fileManager.fileExists(atPath: destinationURL.path) {
            try fileManager.removeItem(at: destinationURL)
        }

        try fileManager.copyItem(at: sourceURL, to: destinationURL)
        return destinationURL
    }
}
