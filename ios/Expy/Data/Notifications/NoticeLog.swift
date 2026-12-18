import Foundation
import Observation

/// The app's own notifications, newest first, kept for the bell on Home.
/// Stored in notices.json (last 40); "unread" means newer than the last
/// time the notification list was opened.
@MainActor @Observable
final class NoticeLog {
    static let shared = NoticeLog()
    private static let limit = 40

    private(set) var items: [AppNotice] = []
    private(set) var lastSeen: Date = .distantPast
    @ObservationIgnored private let url: URL?

    private struct Stored: Codable {
        var items: [AppNotice]
        var lastSeen: Date
    }

    init(url: URL? = URL.applicationSupportDirectory.appending(path: "notices.json")) {
        self.url = url
        guard let url, let data = try? Data(contentsOf: url), let s = try? JSONDecoder().decode(Stored.self, from: data) else { return }
        items = s.items
        lastSeen = s.lastSeen
    }

    var unread: Int { items.count { $0.date > lastSeen } }

    func add(_ kind: AppNotice.Kind, title: String, body: String, date: Date = .now) {
        items.insert(AppNotice(kind: kind, title: title, body: body, date: date), at: 0)
        if items.count > Self.limit { items.removeLast(items.count - Self.limit) }
        persist()
    }

    func remove(_ notice: AppNotice) {
        items.removeAll { $0.id == notice.id }
        persist()
    }

    func clear() {
        items.removeAll()
        persist()
    }

    func markSeen() {
        guard unread > 0 else { return }
        lastSeen = .now
        persist()
    }

    private func persist() {
        guard let url else { return }
        try? FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
        try? JSONEncoder().encode(Stored(items: items, lastSeen: lastSeen)).write(to: url, options: .atomic)
    }
}
