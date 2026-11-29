import Foundation

/// An account's balance as the widgets show it.
struct WidgetAccount: Codable, Equatable, Identifiable, Sendable {
    let id: String
    let name: String
    let isCash: Bool
    let balance: Double
}
