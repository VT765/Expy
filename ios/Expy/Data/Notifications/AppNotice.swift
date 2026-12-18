import Foundation

/// One line in the in-app notification list: a budget alert, recurring
/// entries added, and so on. Bank messages to log live in `ReviewInbox`.
struct AppNotice: Codable, Identifiable, Hashable {
    enum Kind: String, Codable { case budget, recurring, info }

    var id = UUID()
    var kind: Kind
    var title: String
    var body: String
    var date: Date

    var symbol: String {
        switch kind {
        case .budget: "gauge.with.dots.needle.67percent"
        case .recurring: "arrow.triangle.2.circlepath"
        case .info: "sparkles"
        }
    }
}
