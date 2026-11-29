import Foundation

/// Reads and writes `WidgetSnapshot.json` in the App Group container.
enum WidgetSnapshotStore {
    static let fileName = "WidgetSnapshot.json"

    static var url: URL? { AppGroup.containerURL?.appendingPathComponent(fileName) }

    /// The last snapshot the app wrote, or nil (new install, or no App Group).
    static func read() -> WidgetSnapshot? {
        guard let url, let data = try? Data(contentsOf: url) else { return nil }
        return try? decoder.decode(WidgetSnapshot.self, from: data)
    }

    /// Replaces the snapshot atomically, so a widget never reads half a file.
    static func write(_ snapshot: WidgetSnapshot) throws {
        guard let url else { throw CocoaError(.fileNoSuchFile) }
        try encoder.encode(snapshot).write(to: url, options: [.atomic])
    }

    private static let encoder: JSONEncoder = {
        let e = JSONEncoder()
        e.dateEncodingStrategy = .iso8601
        return e
    }()

    private static let decoder: JSONDecoder = {
        let d = JSONDecoder()
        d.dateDecodingStrategy = .iso8601
        return d
    }()
}
