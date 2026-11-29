import Foundation

/// A category as the widgets show it: a top category this cycle (with its
/// amount) or a Quick log button (amount nil).
struct WidgetCategory: Codable, Equatable, Identifiable, Sendable {
    let id: String
    let emoji: String
    let name: String
    let colorHex: String
    var amount: Double?
}
