import SwiftUI

/// Small widget: today's total, number of entries, top category.
struct TodayCard: View {
    let snapshot: InsightsSnapshot
    let categories: [String: ExpenseCategory]

    var body: some View {
        WidgetCard(title: "Today", icon: "sun.max.fill", tone: .blue) {
            BigNumber(value: snapshot.today)
            Text(snapshot.todayCount == 1 ? "1 entry" : "\(snapshot.todayCount) entries")
                .font(.app(13)).foregroundStyle(Theme.sub)
            Spacer(minLength: 0)
            if let top = snapshot.todayTop {
                let c = categories[top.categoryId]
                HStack(spacing: 6) {
                    CategoryIcon(category: c, size: 18)
                    VStack(alignment: .leading, spacing: 0) {
                        Text(c?.name ?? "Other").font(.app(13, .semibold)).foregroundStyle(Theme.ink).lineLimit(1)
                        Text("Top · \(Fmt.money(top.total))").font(.app(11)).foregroundStyle(Theme.sub).lineLimit(1)
                    }
                }
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("Top category \(c?.name ?? "Other"), \(Fmt.money(top.total))")
            } else {
                Text("Nothing spent yet").font(.app(13)).foregroundStyle(Theme.faint)
            }
        }
    }
}
