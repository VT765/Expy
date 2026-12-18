import Foundation

/// A category inside one group (Stay, Food, Rent…), with its own emoji and colour.
struct GroupCategory: Codable, Hashable, Identifiable {
    var id: String = "gc_\(UUID().uuidString.lowercased())"
    var name: String
    var emoji: String
    var colorHex: String

    static let defaults: [GroupCategory] = [
        GroupCategory(id: "gc_food", name: "Food", emoji: "🍽️", colorHex: "#FFB35C"),
        GroupCategory(id: "gc_travel", name: "Travel", emoji: "🚕", colorHex: "#7FB0FF"),
        GroupCategory(id: "gc_stay", name: "Stay", emoji: "🏨", colorHex: "#5FD0C4"),
        GroupCategory(id: "gc_other", name: "Other", emoji: "🧾", colorHex: "#B49CFF"),
    ]

    static func decode(_ json: String) -> [GroupCategory] {
        (try? JSONDecoder().decode([GroupCategory].self, from: Data(json.utf8))) ?? defaults
    }

    static func encode(_ list: [GroupCategory]) -> String {
        (try? JSONEncoder().encode(list)).flatMap { String(data: $0, encoding: .utf8) } ?? "[]"
    }
}
