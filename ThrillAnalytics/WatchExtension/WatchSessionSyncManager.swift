import Foundation
import WatchConnectivity

@MainActor
final class WatchSessionSyncManager: NSObject, ObservableObject {
    static let shared = WatchSessionSyncManager()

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

    @discardableResult
    func transferSessionFile(at fileURL: URL, sessionID: UUID) -> Bool {
        guard WCSession.isSupported() else { return false }

        let session = WCSession.default
        if session.activationState != .activated {
            session.activate()
        }

        guard session.isCompanionAppInstalled else { return false }

        session.transferFile(fileURL, metadata: ["sessionID": sessionID.uuidString])
        return true
    }
}

extension WatchSessionSyncManager: WCSessionDelegate {
    nonisolated func session(_ session: WCSession, activationDidCompleteWith activationState: WCSessionActivationState, error: Error?) {
        if let error {
            print("Watch WCSession activation error: \(error.localizedDescription)")
        }
    }
}
