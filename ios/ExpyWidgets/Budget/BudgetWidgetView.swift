import SwiftUI
import WidgetKit

/// Ring + "₹12,400 left of ₹30,000" + "12 days left · ₹1,030/day", or a
/// prompt to set a budget (opens Settings).
struct BudgetWidgetView: View {
    let snapshot: WidgetSnapshot

    var body: some View {
        if let budget = snapshot.budget {
            VStack(alignment: .leading, spacing: 0) {
                HStack(alignment: .top) {
                    WidgetTitle(text: "Budget")
                    Spacer(minLength: 4)
                    BudgetRingLabel(budget: budget, lineWidth: 6, fontSize: 11)
                        .frame(width: 46, height: 46)
                }
                Spacer(minLength: 2)
                VStack(alignment: .leading, spacing: 2) {
                    Text(budget.left >= 0 ? "\(Fmt.money(budget.left)) left" : "\(Fmt.money(-budget.left)) over")
                        .font(.app(20, .bold))
                        .foregroundStyle(budget.left >= 0 ? Theme.ink : Theme.danger)
                        .lineLimit(1)
                        .minimumScaleFactor(0.6)
                        .widgetAccentable()
                    Text("of \(Fmt.money(budget.total))")
                        .font(.app(12))
                        .foregroundStyle(Theme.sub)
                    if let days = snapshot.budgetDaysLine {
                        Text(days)
                            .font(.app(11, .medium))
                            .foregroundStyle(Theme.sub)
                            .lineLimit(2)
                            .minimumScaleFactor(0.8)
                            .padding(.top, 4)
                    }
                }
                .accessibilityElement(children: .combine)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        } else {
            NoBudgetView()
        }
    }
}
