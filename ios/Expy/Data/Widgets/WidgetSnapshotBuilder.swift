import Foundation

/// Turns entries into the widgets' snapshot, using the app's own insight and
/// analytics code for every figure (nothing is recalculated here). Unit-tested.
enum WidgetSnapshotBuilder {
    /// Shown when a top category has since been deleted.
    private static let fallback = (emoji: "✨", name: "Other", colorHex: "#9DB0C4")

    @MainActor static func build(entries: [Entry], budgets: [Budget], categories: [ExpenseCategory], cycleDay: Int,
                      usage: [String: Int], lockEnabled: Bool,
                      accounts: [Account] = [], allEntries: [Entry] = [], now: Date = .now) -> WidgetSnapshot {
        let insights = Insights.snapshot(entries: entries, budgets: budgets, cycleDay: cycleDay, now: now)
        var s = WidgetSnapshot()

        s.todaySpent = insights.today
        // `week` is the last 7 days with today last: the six before it are the "usual" days.
        let beforeToday = insights.weekTotal - insights.today
        s.usualDailySpend = beforeToday > 0 ? (beforeToday / 6).rounded() : nil

        if let total = insights.monthlyBudget, let status = insights.monthlyStatus {
            s.budget = WidgetBudget(total: total, spent: insights.cycleSpent, left: total - insights.cycleSpent,
                                    daysLeft: insights.daysLeft, perDay: insights.dailyBudget ?? 0, status: status)
        }
        s.pace = WidgetPace(expectedByToday: insights.expectedByToday,
                            aheadBy: insights.expectedByToday.map { insights.cycleSpent - $0 },
                            projectedTotal: insights.projected)

        // This calendar week (Monday first), one bar per day.
        let days = Analytics.series(entries, range: Periods.range(.week, now: now), granularity: .day)
        s.weekDays = days.map(\.total)
        s.todayIndex = days.firstIndex { $0.start <= now && now < $0.end } ?? 0
        s.thisWeekTotal = Analytics.spent(entries, in: Periods.range(.week, now: now))
        s.lastWeekTotal = Analytics.spent(entries, in: Periods.range(.week, offset: -1, now: now))

        let byId = Dictionary(categories.map { ($0.id, $0) }, uniquingKeysWith: { a, _ in a })
        s.topCategories = insights.categories.prefix(3).map { share in
            let c = byId[share.categoryId]
            return WidgetCategory(id: share.categoryId, emoji: c?.emoji ?? fallback.emoji, name: c?.name ?? fallback.name,
                                  colorHex: c?.colorHex ?? fallback.colorHex, amount: share.total)
        }
        // The pie: the same top categories (up to four), with the rest of the cycle as "Other".
        s.categorySlices = insights.categories.map { share in
            let c = byId[share.categoryId]
            return WidgetCategory(id: share.categoryId, emoji: c?.emoji ?? fallback.emoji, name: c?.name ?? fallback.name,
                                  colorHex: c?.colorHex ?? fallback.colorHex, amount: share.total)
        }
        let rest = (insights.cycleSpent - insights.categories.reduce(0) { $0 + $1.total }).rounded(toPlaces: 2)
        if rest > 0 {
            s.categorySlices.append(WidgetCategory(id: WidgetSnapshot.otherSliceId, emoji: "✨", name: "Other",
                                                   colorHex: fallback.colorHex, amount: rest))
        }

        // Balances use every entry, not just the recent window.
        s.accounts = accounts.filter { $0.deletedAt == nil }.sorted { $0.order < $1.order }.map {
            WidgetAccount(id: $0.id, name: $0.name, isCash: $0.isCash, balance: DataStore.balance(of: $0, entries: allEntries))
        }

        // Most-used debit categories first (ties keep the user's order), like Tap's chips.
        s.quickLog = categories.filter { !$0.isCredit && $0.deletedAt == nil && $0.id != Defaults.lentCategoryId }
            .sorted { (usage[$0.id] ?? 0, -$0.order) > (usage[$1.id] ?? 0, -$1.order) }
            .prefix(4)
            .map { WidgetCategory(id: $0.id, emoji: $0.emoji, name: $0.name, colorHex: $0.colorHex) }

        s.lockEnabled = lockEnabled
        s.generatedAt = now
        return s
    }
}
