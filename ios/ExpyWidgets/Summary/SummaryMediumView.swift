import SwiftUI
import WidgetKit

/// Medium: today and this week with every account's balance on the left;
/// this month's spending by category as a donut with its legend on the right.
struct SummaryMediumView: View {
    let snapshot: WidgetSnapshot
    @Environment(\.widgetRenderingMode) private var mode

    private var legend: [(offset: Int, element: WidgetCategory)] { Array(snapshot.categorySlices.enumerated().prefix(3)) }

    var body: some View {
        HStack(alignment: .top, spacing: 14) {
            money
            breakdown.frame(width: 112)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .widgetURL(AppLink.logExpense)
    }

    private var money: some View {
        VStack(alignment: .leading, spacing: 0) {
            VStack(alignment: .leading, spacing: 0) {
                WidgetTitle(text: "Spent today", icon: "indianrupeesign.circle.fill")
                WidgetHero(amount: snapshot.todaySpent, size: 30)
                Text("This week \(Fmt.money(snapshot.thisWeekTotal))")
                    .font(.app(12, .semibold))
                    .foregroundStyle(Theme.sub)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
            .accessibilityElement(children: .combine)
            Spacer(minLength: 6)
            WidgetTile(padding: 7) {
                if snapshot.accounts.isEmpty {
                    Text("Add an account to see balances")
                        .font(.app(11, .medium))
                        .foregroundStyle(Theme.sub)
                } else {
                    VStack(spacing: 3) {
                        ForEach(snapshot.balanceRows(limit: 3)) { a in
                            MoneyRow(label: a.isCash ? "Cash in hand" : a.name, amount: a.balance,
                                     icon: a.isCash ? "banknote" : "building.columns", isBalance: true)
                        }
                    }
                }
            }
        }
    }

    private var breakdown: some View {
        VStack(spacing: 6) {
            CategoryPie(slices: snapshot.categorySlices) {
                if snapshot.sliceTotal > 0 {
                    VStack(spacing: 0) {
                        Text("₹" + Fmt.compact(snapshot.sliceTotal))
                            .font(.app(13, .bold))
                            .monospacedDigit()
                            .foregroundStyle(Theme.ink)
                            .minimumScaleFactor(0.6)
                        Text("month")
                            .font(.app(9, .medium))
                            .foregroundStyle(Theme.sub)
                    }
                    .lineLimit(1)
                    .padding(.horizontal, 12)
                }
            }
            .frame(width: 74, height: 74)
            if legend.isEmpty {
                Text("No spending yet this month")
                    .font(.app(11, .medium))
                    .foregroundStyle(Theme.sub)
                    .multilineTextAlignment(.center)
            }
            VStack(spacing: 2) {
                ForEach(legend, id: \.element.id) { i, s in
                    PieLegendRow(name: s.name, share: snapshot.sliceShare(s), color: s.sliceColor(index: i, mode: mode))
                }
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(snapshot.pieDescription)
    }
}
