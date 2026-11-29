import AppIntents
import SwiftUI
import WidgetKit

/// "Log expense" for Control Center, the Lock Screen and the Action button:
/// opens Expy on Home with the number pad ready.
struct LogExpenseControl: ControlWidget {
    static let kind = "com.varunthacker.expy.logExpense"

    var body: some ControlWidgetConfiguration {
        StaticControlConfiguration(kind: Self.kind) {
            ControlWidgetButton(action: LogExpenseIntent()) {
                Label("Log expense", systemImage: "indianrupeesign.circle.fill")
            }
        }
        .displayName("Log expense")
        .description("Opens Expy ready to type an amount.")
    }
}
