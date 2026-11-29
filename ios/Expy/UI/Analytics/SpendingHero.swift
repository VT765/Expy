import SwiftUI

/// The period's headline, read top to bottom: what I spent, how that
/// compares with the previous period, where it sits against the budget,
/// then the supporting figures (average a day, received, net).
struct SpendingHero: View {
    let stats: Stats
    let previous: Stats
    let budget: PeriodBudget?
    let kind: PeriodKind
    /// Offers to set a budget when there isn't one (nil hides the offer).
    var setBudget: (() -> Void)?

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            VStack(alignment: .leading, spacing: 4) {
                Text("My spending").font(.tFootnote).foregroundStyle(Theme.sub)
                Text(Fmt.money(stats.spent))
                    .font(.app(40, .bold))
                    .lineLimit(1).minimumScaleFactor(0.5)
                    .contentTransition(.numericText(value: stats.spent))
                PreviousPeriodComparison(now: stats.spent, before: previous.spent, period: previousName)
            }
            .accessibilityElement(children: .combine)
            if let budget {
                BudgetMeter(budget: budget)
            } else if let setBudget {
                Button("Set a monthly budget", systemImage: "plus.circle", action: setBudget)
                    .font(.tFootnote.weight(.semibold))
                    .foregroundStyle(Theme.highlight)
                    .frame(minHeight: 44)
            }
            Rectangle().fill(Theme.well).frame(height: 0.5)
            HStack(alignment: .top, spacing: 0) {
                MiniStat(label: "Avg / day", value: Fmt.money(stats.avgPerDay.rounded()))
                MiniStat(label: "Received", value: Fmt.money(stats.credit))
                MiniStat(label: "Net", value: Fmt.flow(spending: stats.net))
            }
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: Theme.cardRadius).fill(Theme.card))
    }

    /// "last month", "last week", "last year", "the previous 30 days".
    private var previousName: String {
        switch kind {
        case .week: "last week"
        case .year: "last year"
        case .month: "last month"
        default: "the previous period"
        }
    }
}
