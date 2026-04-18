import Foundation
import WatchConnectivity

@MainActor
final class PhoneSessionSyncManager: NSObject, ObservableObject {
    static let shared = PhoneSessionSyncManager()

    private override init() {
        super.init()
        activate()
    }

    private func activate() {
        guard WCSession.isSupported() else { return }
        let session = WCSession.default
        session.delegate = self
        session.activate()
    }
}

extension PhoneSessionSyncManager: WCSessionDelegate {
    nonisolated func session(_ session: WCSession, didReceive file: WCSessionFile) {
        do {
            let preferredFilename = (file.metadata?["sessionID"] as? String).map { "\($0).json" }
            _ = try SessionFileStore.importTransferredFile(from: file.fileURL, preferredFilename: preferredFilename)

            Task { @MainActor in
                NotificationCenter.default.post(name: .didImportRideSession, object: nil)
            }
        } catch {
            print("Failed to import transferred session file: \(error.localizedDescription)")
        }
    }

    nonisolated func session(_ session: WCSession, activationDidCompleteWith activationState: WCSessionActivationState, error: Error?) {
        if let error {
            print("Phone WCSession activation error: \(error.localizedDescription)")
        }
    }

    nonisolated func sessionDidBecomeInactive(_ session: WCSession) {}

    nonisolated func sessionDidDeactivate(_ session: WCSession) {
        WCSession.default.activate()
    }
}
