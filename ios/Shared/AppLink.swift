import Foundation

/// The `expy://` links the widgets open, and the app handles.
enum AppLink {
    static let scheme = "expy"

    /// Tap, ready to type an amount.
    static let logExpense = URL(string: "expy://add")!

    /// Tap with this category already picked.
    static func log(categoryId: String) -> URL {
        var c = URLComponents(url: logExpense, resolvingAgainstBaseURL: false)!
        c.queryItems = [URLQueryItem(name: "cat", value: categoryId)]
        return c.url ?? logExpense
    }

    /// Settings (where the budget is set).
    static let settings = URL(string: "expy://settings")!
}
