import SwiftUI
import WidgetKit

/// A budget ring with the share used inside ("58%").
struct BudgetRingLabel: View {
    let budget: WidgetBudget
    var lineWidth = 7.0
    var fontSize = 13.0

    private var used: Double { budget.total > 0 ? budget.spent / budget.total : 0 }

    var body: some View {
        WidgetRing(fraction: used, color: budget.status.color, lineWidth: lineWidth) {
            Text(used, format: .percent.precision(.fractionLength(0)))
                .font(.app(fontSize, .bold))
                .monospacedDigit()
                .minimumScaleFactor(0.6)
                .foregroundStyle(Theme.ink)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(Int((used * 100).rounded())) percent of the budget used, \(budget.status.title)")
    }
}
