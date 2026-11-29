import SwiftUI

/// The collapsed drawer: today's spending as one big number, with a small
/// ring against today's share of the monthly budget.
struct InsightsPeek: View {
    let snapshot: InsightsSnapshot
    /// Room to show the budget line and "Swipe up" hint as well.
    let roomy: Bool

    var body: some View {
        HStack(alignment: .center, spacing: 14) {
            VStack(alignment: .leading, spacing: 2) {
                Text("Spent today").font(.app(13, .medium)).foregroundStyle(Theme.sub)
                BigNumber(value: snapshot.today, size: roomy ? 34 : 26)
                if roomy { detail }
            }
            Spacer(minLength: 8)
            if let daily = snapshot.dailyBudget, let status = snapshot.dailyStatus, daily > 0 {
                ZStack {
                    BudgetRing(used: snapshot.today / daily, status: status, lineWidth: roomy ? 6 : 4)
                    Image(systemName: status.icon).font(.app(roomy ? 14 : 11, .semibold)).foregroundStyle(status.color)
                }
                .frame(width: roomy ? 52 : 34, height: roomy ? 52 : 34)
            }
        }
        .padding(.horizontal, 18)
    }

    @ViewBuilder private var detail: some View {
        Group {
            if let daily = snapshot.dailyBudget {
                if daily <= 0 {
                    Text("This cycle's budget is used up")
                } else if snapshot.today > daily {
                    Text("\(Fmt.money(snapshot.today - daily)) over today's \(Fmt.money(daily))")
                } else {
                    Text("\(Fmt.money(daily - snapshot.today)) left of today's \(Fmt.money(daily))")
                }
            } else if snapshot.today == 0 {
                Text("Nothing spent yet · swipe up for insights")
            } else {
                Text("No monthly budget · swipe up for insights")
            }
        }
        .font(.app(13))
        .foregroundStyle(snapshot.dailyStatus == .over ? Theme.danger : Theme.sub)
        .lineLimit(2)
        .padding(.top, 2)
    }
}
