import Foundation
import Observation

@Observable
final class SessionStore {
    private(set) var sessions: [Session] = []
    private(set) var saveFailed = false
    private let file = URL.documentsDirectory.appending(path: "sessions.json")

    init() {
        guard let data = try? Data(contentsOf: file) else { return }
        if let saved = try? JSONDecoder().decode([Session].self, from: data) {
            sessions = saved
        } else {
            try? data.write(to: URL.documentsDirectory.appending(path: "sessions-backup.json"))
        }
    }

    func add(_ session: Session) {
        sessions.insert(session, at: 0)
        persist()
    }

    func remove(at offsets: IndexSet) {
        for index in offsets.sorted(by: >) { sessions.remove(at: index) }
        persist()
    }

    func clear() {
        sessions = []
        persist()
    }

    private func persist() {
        do {
            try JSONEncoder().encode(sessions).write(to: file, options: [.atomic, .completeFileProtection])
            saveFailed = false
        } catch {
            saveFailed = true
        }
    }
}
