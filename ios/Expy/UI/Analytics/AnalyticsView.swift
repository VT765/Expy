import SwiftData
import SwiftUI

/// One scrolling page in the order that matters most:
/// 1. Balances of every account, right now.
/// 2. Companies: spent for each, paid back, still owed to you.
/// 3. People: owed to you (green) and you owe (red), person by person.
/// 4. My daily spending (personal only) for the month.
/// 5. Spent on others this month, per person.
/// 6. Where my own money went, by category.
/// ‹ Month › changes 4–6; 1–3 are always as of now.
struct AnalyticsView: View {
    @Query(filter: #Predicate<Entry> { $0.deletedAt == nil }) private var entries: [Entry]
    @Query private var allCategories: [ExpenseCategory]
    @Query(filter: #Predicate<Budget> { $0.deletedAt == nil }) private var budgets: [Budget]
    @Query private var settingsList: [AppSettings]
    @Query(filter: #Predicate<Account> { $0.deletedAt == nil }, sort: \Account.order) private var accounts: [Account]
    @Query(filter: #Predicate<Person> { $0.deletedAt == nil }, sort: \Person.order) private var people: [Person]
    @AppStorage(Companies.key) private var companyRaw = ""
    @Environment(\.appRouter) private var router

    @State private var model = AnalyticsModel()
    @State private var offset = 0
    @State private var showing: PersonRoute?
    @State private var addingCompany = false
    @State private var companyName = ""

    private var categories: [String: ExpenseCategory] { Dictionary(allCategories.map { ($0.id, $0) }, uniquingKeysWith: { a, _ in a }) }

    private var key: AnalyticsModel.Key {
        AnalyticsModel.Key(kind: .month, offset: offset, from: .now, to: .now, cycleDay: settingsList.first?.cycleStartDay ?? 1,
                           granularity: .day,
                           entryCount: entries.count, entryStamp: entries.map(\.updatedAt).max() ?? .distantPast,
                           budgetStamp: budgets.map(\.updatedAt).max() ?? .distantPast,
                           accountStamp: accounts.map(\.updatedAt).max() ?? .distantPast)
    }

    var body: some View {
        let snap = model.snapshot(entries: entries, budgets: budgets, accounts: accounts, key: key)
        let companyIds = Companies.ids(companyRaw)
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                header(snap.range.label)
                if !accounts.isEmpty {
                    BalancesSection(accounts: accounts, balances: snap.balances)
                }
                CompaniesSection(lines: MoneyLines.companies(entries, people: people, companyIds: companyIds),
                                 open: open, add: startAddingCompany)
                PeopleOwedSection(lines: MoneyLines.owed(entries, people: people, companyIds: companyIds), open: open)
                DailySpendingSection(stats: snap.stats, today: offset == 0 ? todaySpent : nil)
                OthersSpendingSection(lines: MoneyLines.spentOnOthers(entries, range: snap.range, people: people, companyIds: companyIds),
                                      open: open)
                AnalyticsCard(title: "By category", caption: "my share") {
                    if snap.stats.categories.isEmpty {
                        Text("Nothing spent this month yet.").font(.app(14)).foregroundStyle(Theme.sub)
                    } else {
                        CategoryBreakdownList(totals: snap.stats.categories, previous: snap.previous.categories,
                                              categories: categories, open: openCategory)
                    }
                }
            }
            .animation(.smooth(duration: 0.35), value: snap.range.start)
            .padding(.horizontal, Theme.gutter)
            .padding(.bottom, 32)
        }
        .scrollContentBackground(.visible)
        .background(Theme.canvas)
        .sheet(item: $showing) { route in
            NavigationStack {
                PersonDetailView(personId: route.personId)
                    .toolbar {
                        ToolbarItem(placement: .cancellationAction) {
                            Button("Done") { showing = nil }.tint(Theme.ink)
                        }
                    }
            }
        }
        .alert("Add company", isPresented: $addingCompany) {
            TextField("Name, e.g. Valtora", text: $companyName).textInputAutocapitalization(.words)
            Button("Cancel", role: .cancel) {}
            Button("Add", action: addCompany)
        } message: {
            Text("When you pay for work, log it under Others and pick the company. Their payment settles it.")
        }
    }

    /// "Analytics" with ‹ December › beside it.
    private func header(_ label: String) -> some View {
        HStack {
            Text("Analytics").font(.app(30, .bold)).accessibilityAddTraits(.isHeader)
            Spacer(minLength: 8)
            HStack(spacing: 2) {
                PeriodNavButton(title: "Previous month", icon: "chevron.left") { step(-1) }
                Text(label).font(.app(14, .semibold)).lineLimit(1).minimumScaleFactor(0.8)
                PeriodNavButton(title: "Next month", icon: "chevron.right") { step(1) }
                    .disabled(offset >= 0)
            }
            .background(Capsule().fill(Theme.card))
        }
        .padding(.top, 12)
    }

    /// My own spending today.
    private var todaySpent: Double {
        let start = Calendar.current.startOfDay(for: .now)
        return Money.rupees(entries.filter { $0.isMySpending && $0.date >= start }.reduce(0) { $0 + $1.amountPaise })
    }

    private func step(_ by: Int) {
        offset = min(0, offset + by)
    }

    private func open(_ personId: String) {
        Haptics.selection()
        showing = PersonRoute(personId: personId)
    }

    private func openCategory(_ id: String) {
        router?.showHistory(HistoryRequest(categoryId: id, forWhom: .me, kind: .month, offset: offset,
                                           period: model.snapshot(entries: entries, budgets: budgets, accounts: accounts, key: key).range))
    }

    private func startAddingCompany() {
        companyName = ""
        addingCompany = true
    }

    private func addCompany() {
        let n = companyName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !n.isEmpty else { return }
        let p = DataStore.shared.addPerson(name: n)
        if !Companies.ids(companyRaw).contains(p.id) { companyRaw = Companies.toggling(p.id, in: companyRaw) }
        Haptics.success()
    }
}
