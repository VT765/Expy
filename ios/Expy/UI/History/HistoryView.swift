import SwiftData
import SwiftUI

/// "Expenses": Today / This Week / This Month / All with ‹ › to step through
/// earlier periods, summary card, entries grouped by day or by category,
/// swipe actions, tap to edit.
struct HistoryView: View {
    @Query(filter: #Predicate<Person> { $0.deletedAt == nil }) private var people: [Person]
    @Query(filter: #Predicate<Entry> { $0.deletedAt == nil }, sort: \Entry.date, order: .reverse)
    private var entries: [Entry]
    @Query private var allCategories: [ExpenseCategory]
    @Query private var settingsList: [AppSettings]
    @Query(filter: #Predicate<Account> { $0.deletedAt == nil }, sort: \Account.order) private var accounts: [Account]

    @AppStorage("historyRange") private var range = PeriodKind.month.rawValue
    @AppStorage("historyGrouping") private var grouping = "day" // day | category
    /// Periods back from the current one; reset when the range pill changes.
    @State private var offset = 0
    /// Offset to use once a range change from a request has gone through
    /// (the range change itself resets the offset).
    @State private var pendingOffset: Int?
    @Environment(\.appRouter) private var router
    @State private var model = HistoryModel()
    @State private var filters = HistoryFilters()
    @State private var showFilters = false
    @State private var searching = false
    @State private var inbox = ReviewInbox.shared
    @State private var reviewing = false

    private var categoryById: [String: ExpenseCategory] { Dictionary(allCategories.map { ($0.id, $0) }, uniquingKeysWith: { a, _ in a }) }
    private var accountNames: [String: String] { Dictionary(accounts.map { ($0.id, $0.name) }, uniquingKeysWith: { a, _ in a }) }
    private var personNames: [String: String] { Dictionary(people.map { ($0.id, $0.name) }, uniquingKeysWith: { a, _ in a }) }

    var body: some View {
        let categories = categoryById
        let cycleDay = settingsList.first?.cycleStartDay ?? 1
        let kind = PeriodKind(rawValue: range) ?? .month
        let key = HistoryModel.key(range: range, offset: kind == .all ? 0 : offset, cycleDay: cycleDay, grouping: grouping,
                                   filters: filters, entries: entries, categories: allCategories)
        let res = model.result(entries: entries, categories: categories, key: key)
        let names = accountNames
        let personNames = personNames
        let splits = HistoryItem.splits(in: entries)
        VStack(spacing: 0) {
            HistoryHeader(searching: $searching, filters: $filters, grouping: $grouping, accounts: accounts,
                          categories: allCategories.filter { $0.deletedAt == nil }.sorted { $0.order < $1.order },
                          showFilters: openFilters, endSearch: endSearch)
            if searching {
                HistorySearchField(query: $filters.query)
                    .transition(.move(edge: .top).combined(with: .opacity))
            }
            ScrollView(.horizontal) {
                Pills(options: [("today", "Today"), ("week", "This Week"), ("month", "This Month"), ("all", "All")], selection: $range)
                    .padding(.horizontal, Theme.gutter)
            }
            .scrollIndicators(.hidden)
            if kind != .all {
                // ‹ Nov 25 › — the same control as Analytics; the dates pickers are unused here.
                PeriodSelector(kind: kind, label: Periods.range(kind, offset: offset, cycleDay: cycleDay).label,
                               offset: $offset, from: .constant(.now), to: .constant(.now), onChange: {})
                    .padding(.horizontal, Theme.gutter).padding(.top, 8)
                    .transition(.opacity)
            }
            if inbox.count > 0 {
                ReviewBanner(count: inbox.count, action: openReview)
                    .padding(.horizontal, Theme.gutter).padding(.top, 12)
            }
            HistorySummaryCard(spent: res.spent, received: res.received, othersSpent: res.othersSpent)
                .padding(.horizontal, Theme.gutter).padding(.top, 12)

            if res.count == 0 {
                HistoryEmptyState(filtering: filters.isActive, pastPeriod: kind != .all && offset < 0, clear: clearFilters)
            } else {
                List {
                    ForEach(res.sections) { section in
                        Section {
                            ForEach(HistoryItem.rows(section.items, splits: splits)) { item in
                                let e = item.entry
                                let split = Self.splitParts(item, names: personNames)
                                HistoryListRow(entry: e, category: categories[e.categoryId] ?? categories[Defaults.otherCategoryId],
                                               accountName: e.accountId.flatMap { names[$0] },
                                               toAccountName: e.toAccountId.flatMap { names[$0] },
                                               personName: split.isEmpty ? e.personId.flatMap { personNames[$0] } : Self.tag(split),
                                               partners: item.partners, split: split, accounts: accounts,
                                               byCategory: grouping == "category")
                            }
                        } header: {
                            HistorySectionHeader(title: section.title, count: HistoryItem.rows(section.items, splits: splits).count,
                                                 total: section.total,
                                                 share: res.spent > 0 ? section.total / res.spent : 0,
                                                 colorHex: categories[section.id]?.colorHex, byCategory: grouping == "category")
                        }
                    }
                }
                .listStyle(.plain)
                .scrollContentBackground(.hidden)
                .environment(\.defaultMinListHeaderHeight, 1)
                .contentMargins(.top, 0, for: .scrollContent)
                .listSectionSpacing(0)
            }
        }
        .background(Theme.canvas)
        .onChange(of: range) { _, _ in
            offset = pendingOffset ?? 0
            pendingOffset = nil
        }
        .onChange(of: router?.historyRequest) { _, r in if let r { apply(r) } }
        .onAppear { if let r = router?.historyRequest { apply(r) } }
        .animation(.easeOut(duration: 0.2), value: filters)
        .animation(.easeOut(duration: 0.2), value: grouping)
        .animation(.easeOut(duration: 0.2), value: range)
        .sheet(isPresented: $showFilters) { FilterSheet(filters: $filters) }
        .sheet(isPresented: $reviewing) { ReviewInboxView() }
        .onReceive(NotificationCenter.default.publisher(for: .openReviewInbox)) { _ in openReview() }
        #if DEBUG
        .onAppear(perform: applyDemoState)
        #endif
    }

    /// Analytics asked for one category over a period.
    private func apply(_ r: HistoryRequest) {
        router?.historyRequest = nil
        searching = false
        filters = r.filters
        if range != r.range {
            pendingOffset = r.offset
            range = r.range
        } else {
            offset = r.offset
        }
    }

    private func openReview() { reviewing = true }
    private func openFilters() { showFilters = true }

    private func endSearch() { filters.query = "" }

    private func clearFilters() {
        withAnimation {
            filters = HistoryFilters()
            searching = false
        }
    }

    #if DEBUG
    private func applyDemoState() {
        if let q = Demo.value("-demoSearch") { searching = true; filters.query = q }
        if let g = Demo.value("-demoGroup") { grouping = g }
    }
    #endif
}

extension HistoryView {
    /// A split's parts as "You" / the person's name with amounts; empty when not split.
    static func splitParts(_ item: HistoryItem, names: [String: String]) -> [(name: String, amount: Double)] {
        guard !item.partners.isEmpty else { return [] }
        return ([item.entry] + item.partners).map { p in
            (p.forOthers ? p.personId.flatMap { names[$0] } ?? "Others" : "You", p.amount)
        }
    }

    /// The row's tag for a split: "Rahul", or "Rahul +1" with more people.
    static func tag(_ split: [(name: String, amount: Double)]) -> String {
        let others = split.map(\.name).filter { $0 != "You" }
        guard let first = others.first else { return "Others" }
        return others.count > 1 ? "\(first) +\(others.count - 1)" : first
    }
}
