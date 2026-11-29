import SwiftUI
import WidgetKit

/// Small: today's spending as the big number with the category donut beside
/// it, then this week, cash in hand and all banks together.
struct SummarySmallView: View {
    let snapshot: WidgetSnapshot

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .top, spacing: 4) {
                WidgetTitle(text: "Today", icon: "indianrupeesign.circle.fill")
                Spacer(minLength: 0)
                CategoryPie(slices: snapshot.categorySlices, innerRatio: 0.55) { EmptyView() }
                    .frame(width: 34, height: 34)
            }
            WidgetHero(amount: snapshot.todaySpent, size: 28)
                .padding(.top, -6)
            Spacer(minLength: 4)
            WidgetTile(padding: 7) {
                VStack(spacing: 3) {
                    MoneyRow(label: "Week", amount: snapshot.thisWeekTotal, icon: "calendar")
                    if let cash = snapshot.cashInHand {
                        MoneyRow(label: "Cash", amount: cash, icon: "banknote", isBalance: true)
                    }
                    if let banks = snapshot.bankTotal {
                        MoneyRow(label: snapshot.bankAccounts.count == 1 ? "Bank" : "Banks", amount: banks,
                                 icon: "building.columns", isBalance: true)
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .accessibilityElement(children: .combine)
        .accessibilityValue(snapshot.pieDescription)
        .widgetURL(AppLink.logExpense)
    }
}
