import SwiftUI
import WidgetKit

/// A filling ring with the percentage used, or "Set" (opens Settings) without a budget.
struct LockBudgetView: View {
    let snapshot: WidgetSnapshot

    var body: some View {
        if let budget = snapshot.budget, budget.total > 0 {
            let used = budget.spent / budget.total
            Gauge(value: min(1, max(0, used))) {
                Image(systemName: "indianrupeesign")
            } currentValueLabel: {
                Text("\(Int((used * 100).rounded()))%")
                    .font(.app(14, .bold))
                    .minimumScaleFactor(0.6)
            }
            .gaugeStyle(.accessoryCircularCapacity)
            .widgetAccentable()
            .accessibilityLabel("Budget \(Int((used * 100).rounded())) percent used, \(Fmt.money(budget.left)) left")
        } else {
            ZStack {
                AccessoryWidgetBackground()
                VStack(spacing: 1) {
                    Image(systemName: "chart.pie").font(.app(15, .semibold))
                    Text("Set").font(.app(11, .semibold))
                }
            }
            .accessibilityLabel("No budget set")
            .accessibilityHint("Opens Settings")
            .widgetURL(AppLink.settings)
        }
    }
}
