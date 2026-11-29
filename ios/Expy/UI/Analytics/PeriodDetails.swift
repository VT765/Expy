import SwiftUI

/// Everything below the headline once a period has entries: where it went,
/// spending over time, the trend across periods, then the detail. Tapping a
/// category opens History filtered to it for this period.
struct PeriodDetails: View {
    let snap: AnalyticsModel.Snapshot
    let categories: [String: ExpenseCategory]
    let kind: PeriodKind
    @Binding var granularity: ChartGranularity?
    @Binding var selectedBar: Date?
    /// Opens History on one category (mine or spent on others) for this period.
    let openCategory: (String, ForWhom) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            if !snap.stats.categories.isEmpty {
                AnalyticsCard(title: "Where it went") {
                    VStack(alignment: .leading, spacing: 20) {
                        CategoryShareBar(totals: snap.stats.categories, categories: categories)
                        CategoryBreakdownList(totals: snap.stats.categories, previous: snap.previous.categories,
                                              categories: categories, open: { openCategory($0, .me) })
                    }
                }
            }
            if snap.stats.spent > 0 && !snap.series.isEmpty {
                AnalyticsCard(title: "Spending over time") {
                    VStack(alignment: .leading, spacing: 14) {
                        if snap.granularityOptions.count > 1 {
                            Picker("Group by", selection: groupBy) {
                                ForEach(snap.granularityOptions) { Text($0.title).tag($0) }
                            }
                            .pickerStyle(.segmented)
                        }
                        SpendingBarChart(buckets: snap.series, granularity: snap.granularity,
                                         budgetPerDay: snap.periodBudget?.perDay, selectedBar: $selectedBar)
                    }
                }
            }
            if let insight = snap.insight {
                ChangeRecapCard(category: categories[insight.categoryId], delta: insight.delta).padding(.top, 12)
            }
            if let trend = snap.trend, trend.contains(where: { $0.total > 0 }) {
                AnalyticsCard(title: "Trend · last \(trend.count) \(unitName)s") {
                    TrendChart(points: trend, unitName: unitName)
                }
            }
            if let budget = snap.budget, !budget.categories.isEmpty {
                AnalyticsCard(title: "Category budgets") {
                    BudgetCard(total: nil, categoryLines: budget.categories, daysLeft: budget.daysLeft, categories: categories)
                }
            }
            if !snap.stats.othersCategories.isEmpty {
                AnalyticsCard(title: "Spent on others") {
                    VStack(alignment: .leading, spacing: 14) {
                        HStack(alignment: .firstTextBaseline) {
                            Text(Fmt.money(snap.stats.othersSpent)).font(.app(22, .bold))
                            Text("not in My spending").font(.tFootnote).foregroundStyle(Theme.sub)
                        }
                        CategoryBreakdownList(totals: snap.stats.othersCategories, previous: snap.previous.othersCategories,
                                              categories: categories, shareOf: "spent on others",
                                              open: { openCategory($0, .others) })
                        OwedToYouRow()
                    }
                }
            }
            if !snap.stats.top.isEmpty {
                AnalyticsCard(title: "Top expenses", padded: false) {
                    TopExpensesList(entries: snap.stats.top, categories: categories)
                }
            }
        }
    }

    /// Picking a grouping clears the tapped bar, since its dates no longer line up.
    private var groupBy: Binding<ChartGranularity> {
        Binding(get: { snap.granularity }, set: { g in
            Haptics.selection()
            selectedBar = nil
            withAnimation(.smooth(duration: 0.3)) { granularity = g }
        })
    }

    private var unitName: String {
        switch kind {
        case .week: "week"
        case .year: "year"
        default: "month"
        }
    }
}
