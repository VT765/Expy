import AppIntents
import Foundation

/// Opens Expy on Home (Tap), ready to type an amount. Used by the "Log
/// expense" control in Control Center, on the Lock Screen and on the Action
/// button. The app comes to the foreground before the intent runs.
/// iOS 26+ (for `supportedModes`); only the widget extension (iOS 27) uses it,
/// while the app, which also compiles this folder, still supports iOS 17.
@available(iOS 26.0, *)
struct LogExpenseIntent: AppIntent {
    static let title: LocalizedStringResource = "Log expense"
    static let description = IntentDescription("Opens Expy ready to type an amount.")
    static let supportedModes: IntentModes = .foreground(.immediate)

    @MainActor
    func perform() async throws -> some IntentResult {
        LogExpenseRequest.post()
        return .result()
    }
}
