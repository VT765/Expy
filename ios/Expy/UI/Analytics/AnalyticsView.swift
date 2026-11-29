import SwiftData
import SwiftUI

/// Week / Month / Year / Custom with ‹ › navigation, then the headline
/// (spent, change vs the previous period, budget), spending over time by
/// day / week / month, where it went, the trend, the detail and balances.
/// (Excel and CSV export live in Settings → Data.) Switching period or grouping animates the figures and charts.
struct AnalyticsView: View {
    @Query(filter: #Predicate<Entry> { $0.deletedAt == nil }) private var entries: [Entry]
    @Query private var allCategories: [ExpenseCategory]
    @Query(filter: #Predicate<Budget> { $0.deletedAt == nil }) private var budgets: [Budget]
    @Query private var settingsList: [AppSettings]
    @Query(filter: #Predicate<Account> { $0.deletedAt == nil }, sort: \Account.order) private var accounts: [Account]
    @Environment(\.appRouter) private var router

    @State private var model = AnalyticsModel()
    @State private var kind: PeriodKind = .month
    @State private var offset = 0
    @State private var customFrom = Calendar.current.date(byAdding: .day, value: -29, to: .now) ?? .now
    @State private var customTo = Date.now
    @State private var selectedBar: Date?
    /// "Spending over time" grouping; nil = the period's default.
    @State private var granularity: ChartGranularity?

    private var categories: [String: ExpenseCategory] { Dictionary(allCategories.map { ($0.id, $0) }, uniquingKeysWith: { a, _ in a }) }

    private var key: AnalyticsModel.Key {
        AnalyticsModel.Key(kind: kind, offset: offset, from: customFrom, to: customTo, cycleDay: settingsList.first?.cycleStartDay ?? 1,
                           granularity: granularity,
                           entryCount: entries.count, entryStamp: entries.map(\.updatedAt).max() ?? .distantPast,
                           budgetStamp: budgets.map(\.updatedAt).max() ?? .distantPast,
                           accountStamp: accounts.map(\.updatedAt).max() ?? .distantPast)
    }

    var body: some View {
        let snap = model.snapshot(entries: entries, budgets: budgets, accounts: accounts, key: key)
        let cats = categories
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                Text("Analytics").font(.tTitle).frame(maxWidth: .infinity).frame(height: 56).accessibilityAddTraits(.isHeader)
                ScrollView(.horizontal) {
                    Pills(options: [(PeriodKind.week, "Week"), (.month, "Month"), (.year, "Year"), (.custom, "Custom")], selection: $kind)
                }
                .scrollIndicators(.hidden)
                PeriodSelector(kind: kind, label: snap.range.label, offset: $offset, from: $customFrom, to: $customTo,
                               onChange: clearSelection)
                    .padding(.top, 12)
                // An empty past period needs no budget meter: nothing was spent against it.
                SpendingHero(stats: snap.stats, previous: snap.previous,
                             budget: snap.stats.count == 0 && snap.periodBudget?.elapsed == nil ? nil : snap.periodBudget, kind: kind,
                             setBudget: kind == .month && offset == 0 ? openSettings : nil)
                    .padding(.top, 16)
                if snap.stats.count == 0 {
                    EmptyPeriodCard(rangeLabel: snap.range.label, isCurrent: offset == 0 && kind != .custom,
                                    showPrevious: kind == .custom ? nil : showPrevious)
                } else {
                    PeriodDetails(snap: snap, categories: cats, kind: kind, granularity: $granularity,
                                  selectedBar: $selectedBar) { id, who in
                        router?.showHistory(HistoryRequest(categoryId: id, forWhom: who, kind: kind, offset: offset, period: snap.range))
                    }
                }
                if !accounts.isEmpty {
                    VStack(alignment: .leading, spacing: 10) {
                        SectionLabel(text: "Balances today").accessibilityAddTraits(.isHeader)
                        AccountBalancesStrip(accounts: accounts, balances: snap.balances)
                    }
                    .padding(.top, 28)
                }
            }
            // Period and grouping changes roll the numbers and grow the bars into place.
            .animation(.smooth(duration: 0.35), value: snap.range.start)
            .animation(.smooth(duration: 0.35), value: snap.range.end)
            .padding(.horizontal, Theme.gutter)
            .padding(.bottom, 32)
        }
        .scrollContentBackground(.visible)
        .background(Theme.canvas)
        .onChange(of: kind) { _, _ in kindChanged() }
        #if DEBUG
        .defaultScrollAnchor(UnitPoint(x: 0.5, y: Demo.value("-demoAnchor").flatMap(Double.init) ?? (Demo.value("-demoAnchor") == "mid" ? 0.55 : 0)))
        .onAppear { applyDemoState(snap) }
        #endif
    }

    private func clearSelection() {
        selectedBar = nil
    }

    private func kindChanged() {
        offset = 0
        granularity = nil
        clearSelection()
    }

    private func showPrevious() {
        Haptics.selection()
        clearSelection()
        offset -= 1
    }

    private func openSettings() { router?.showSettings() }

    #if DEBUG
    private func applyDemoState(_ snap: AnalyticsModel.Snapshot) {
        guard Demo.has("-demoSelect") else { return }
        selectedBar = Calendar.current.date(byAdding: .day, value: -1, to: .now)
    }
    #endif
}
