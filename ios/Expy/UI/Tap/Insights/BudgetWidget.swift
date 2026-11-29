import SwiftUI

/// Wide widget: monthly budget vs spent, with a ring that turns amber near
/// the limit and red past it.
struct BudgetWidget: View {
    let snapshot: InsightsSnapshot

    var body: some View {
        WidgetCard(title: "Budget · \(snapshot.cycleLabel)", icon: "gauge.with.dots.needle.67percent", tone: .violet) {
            if let budget = snapshot.monthlyBudget, let status = snapshot.monthlyStatus {
                let used = snapshot.cycleSpent / budget
                HStack(spacing: 16) {
                    ZStack {
                        BudgetRing(used: used, status: status)
                        Text(used, format: .percent.precision(.fractionLength(0)))
                            .font(.app(15, .bold)).monospacedDigit()
                            .foregroundStyle(Theme.ink)
                            .minimumScaleFactor(0.6)
                    }
                    .frame(width: 78, height: 78)
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Spent").font(.app(12)).foregroundStyle(Theme.sub)
                        BigNumber(value: snapshot.cycleSpent, size: 24)
                        Text(snapshot.cycleSpent > budget ? "Over by \(Fmt.money(snapshot.cycleSpent - budget))"
                                                          : "\(Fmt.money(budget - snapshot.cycleSpent)) left of \(Fmt.money(budget))")
                            .font(.app(13, .semibold))
                            .foregroundStyle(status == .over ? Theme.danger : Theme.ink)
                        Label(status.title, systemImage: status.icon)
                            .font(.app(12, .semibold))
                            .foregroundStyle(status.color)
                    }
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
                    Spacer(minLength: 0)
                }
                Text("\(snapshot.daysLeft) \(snapshot.daysLeft == 1 ? "day" : "days") left · \(Fmt.money(snapshot.dailyBudget ?? 0))/day to stay on budget")
                    .font(.app(12)).foregroundStyle(Theme.sub)
            } else {
                Text("No monthly budget set").font(.app(17, .semibold)).foregroundStyle(Theme.ink)
                Text("Add one in Settings › Budget to see what's left and how fast you're spending it.")
                    .font(.app(13)).foregroundStyle(Theme.sub)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }
}
