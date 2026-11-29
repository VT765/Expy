import Foundation

/// Hands "open Tap" from `LogExpenseIntent` to the app. `pending` covers a
/// cold launch, when the app's views aren't listening yet.
@MainActor
enum LogExpenseRequest {
    static let notification = Notification.Name("expy.logExpense")
    static var pending = false

    static func post() {
        pending = true
        NotificationCenter.default.post(name: notification, object: nil)
    }
}
