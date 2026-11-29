import SwiftUI
import WidgetKit

/// "Today ₹840", "₹200 less than usual", and + to open Tap.
struct TodayWidgetView: View {
    let snapshot: WidgetSnapshot

    private var comparisonColor: Color {
        guard let usual = snapshot.usualDailySpend, snapshot.todaySpent > 0 else { return Theme.sub }
        return snapshot.todaySpent <= usual ? Theme.positive : Theme.warning
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .top) {
                WidgetTitle(text: "Today")
                Spacer(minLength: 4)
                Link(destination: AppLink.logExpense) { LogButtonLabel() }
            }
            Spacer(minLength: 4)
            VStack(alignment: .leading, spacing: 4) {
                WidgetHero(amount: snapshot.todaySpent, size: 32)
                Text(snapshot.usualComparison ?? "No spending yet today")
                    .font(.app(12, .medium))
                    .foregroundStyle(comparisonColor)
                    .lineLimit(2)
            }
            .accessibilityElement(children: .combine)
            .accessibilityLabel("Spent today \(Fmt.money(snapshot.todaySpent)). \(snapshot.usualComparison ?? "No spending yet today")")
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .widgetURL(AppLink.logExpense)
    }
}
