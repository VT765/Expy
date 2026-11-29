import SwiftUI
import WidgetKit

/// Today and the budget ring on top, then the week's bars, then the three
/// biggest categories this cycle.
struct OverviewWidgetView: View {
    let snapshot: WidgetSnapshot

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .top, spacing: 12) {
                VStack(alignment: .leading, spacing: 3) {
                    WidgetTitle(text: "Today")
                    WidgetHero(amount: snapshot.todaySpent, size: 28)
                    Text(snapshot.usualComparison ?? "No spending yet today")
                        .font(.app(12))
                        .foregroundStyle(Theme.sub)
                        .lineLimit(1)
                }
                .accessibilityElement(children: .combine)
                Spacer(minLength: 0)
                if let budget = snapshot.budget {
                    BudgetRingLabel(budget: budget, lineWidth: 6, fontSize: 12).frame(width: 58, height: 58)
                } else {
                    Link(destination: AppLink.settings) {
                        Label("Set a budget", systemImage: "chart.pie")
                            .font(.app(13, .semibold))
                            .foregroundStyle(Theme.highlight)
                    }
                }
            }
            if let budget = snapshot.budget {
                // The budget on its own full-width row, so nothing gets cut off.
                HStack(alignment: .firstTextBaseline) {
                    Text(budget.left >= 0 ? "\(Fmt.money(budget.left)) left of \(Fmt.money(budget.total))"
                                          : "\(Fmt.money(-budget.left)) over \(Fmt.money(budget.total))")
                        .font(.app(14, .bold))
                        .foregroundStyle(budget.left >= 0 ? Theme.ink : Theme.danger)
                    Spacer(minLength: 8)
                    if let days = snapshot.budgetDaysLine {
                        Text(days).font(.app(12)).foregroundStyle(Theme.sub)
                    }
                }
                .lineLimit(1)
                .minimumScaleFactor(0.8)
                .accessibilityElement(children: .combine)
            }
            Rectangle().fill(Theme.well).frame(height: 0.5)
            VStack(alignment: .leading, spacing: 6) {
                WeekBars(days: snapshot.weekDays, todayIndex: snapshot.todayIndex, height: 48)
                Text(snapshot.weekSummary)
                    .font(.app(12, .medium))
                    .foregroundStyle(Theme.sub)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
            Rectangle().fill(Theme.well).frame(height: 0.5)
            VStack(alignment: .leading, spacing: 8) {
                WidgetTitle(text: "Top categories this month")
                if snapshot.topCategories.isEmpty {
                    Text("Nothing spent yet this month").font(.app(13)).foregroundStyle(Theme.sub)
                }
                ForEach(snapshot.topCategories) { c in
                    TopCategoryRow(category: c, cycleTotal: snapshot.budget?.spent ?? snapshot.topCategories.compactMap(\.amount).reduce(0, +))
                }
            }
            Spacer(minLength: 0)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }
}
