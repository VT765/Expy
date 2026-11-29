import Foundation
import Testing
@testable import Expy

/// The widgets' snapshot: built from the app's own insights, and turned over
/// at midnight when the app hasn't run.
@MainActor
struct WidgetSnapshotTests {
    /// Thursday 26 Nov 2026, mid-afternoon; the week runs Mon 23 – Sun 29.
    private let now = TestData.date(2026, 11, 26, 15)

    private var entries: [Entry] {
        let forOthers = TestData.entry(200, date: TestData.date(2026, 11, 25))
        forOthers.forOthers = true
        return [
            TestData.entry(300, category: "cat_food", date: TestData.date(2026, 11, 26, 9)),       // today
            TestData.entry(600, category: "cat_groceries", date: TestData.date(2026, 11, 24)),    // Tue, this week
            TestData.entry(1_000, category: "cat_food", date: TestData.date(2026, 11, 20)),       // Fri, last week
            TestData.entry(500, kind: .credit, category: "inc_salary", date: TestData.date(2026, 11, 25)),
            forOthers,
        ]
    }

    private var categories: [ExpenseCategory] {
        [("cat_food", "Food", "🍔", 0), ("cat_transport", "Transport", "🚕", 1), ("cat_shopping", "Shopping", "🛍️", 2),
         ("cat_groceries", "Groceries", "🛒", 5)]
            .map { ExpenseCategory(id: $0.0, name: $0.1, emoji: $0.2, colorHex: "#FF6B6B", order: $0.3, updatedAt: .distantPast) }
        + [ExpenseCategory(id: "inc_salary", kind: .credit, name: "Salary", emoji: "💼", colorHex: "#5FD38D", order: 0, updatedAt: .distantPast)]
    }

    private func build(budget: Double? = 30_000) -> WidgetSnapshot {
        let budgets = budget.map { [Budget(id: "b", categoryId: nil, amountPaise: Money.paise($0), updatedAt: .distantPast)] } ?? []
        return WidgetSnapshotBuilder.build(entries: entries, budgets: budgets, categories: categories, cycleDay: 1,
                                           usage: ["cat_groceries": 5, "cat_food": 2], lockEnabled: true, now: now)
    }

    @Test func todayAndUsualCountOnlyMySpending() {
        let s = build()
        #expect(s.todaySpent == 300)
        // The six days before today hold ₹1,600 of my spending.
        #expect(s.usualDailySpend == 267)
    }

    @Test func budgetAndPaceComeFromTheInsights() {
        let s = build()
        #expect(s.budget == WidgetBudget(total: 30_000, spent: 1_900, left: 28_100, daysLeft: 5,
                                         perDay: s.budget?.perDay ?? -1, status: .onTrack))
        #expect(s.pace.expectedByToday == 26_000)   // 26 of 30 days
        #expect(s.pace.aheadBy == -24_100)
        #expect(s.pace.projectedTotal > 0)
    }

    @Test func noBudgetMeansNoBudgetOrExpectedPace() {
        let s = build(budget: nil)
        #expect(s.budget == nil)
        #expect(s.pace.expectedByToday == nil && s.pace.aheadBy == nil)
    }

    @Test func weekRunsMondayToSunday() {
        let s = build()
        #expect(s.weekDays == [0, 600, 0, 300, 0, 0, 0])
        #expect(s.todayIndex == 3)
        #expect(s.thisWeekTotal == 900)
        #expect(s.lastWeekTotal == 1_000)
    }

    @Test func categoriesForTopAndQuickLog() {
        let s = build()
        #expect(s.topCategories.map(\.name) == ["Food", "Groceries"])
        #expect(s.topCategories.first?.amount == 1_300)
        #expect(s.quickLog.map(\.id) == ["cat_groceries", "cat_food", "cat_transport", "cat_shopping"])
        #expect(s.lockEnabled)
        #expect(s.generatedAt == now)
    }

    @Test func roundTripsThroughJSON() throws {
        let s = build()
        let data = try JSONEncoder().encode(s)
        #expect(try JSONDecoder().decode(WidgetSnapshot.self, from: data) == s)
    }

    @Test func nextDayStartsTodayAtZero() {
        let s = build().asOf(TestData.date(2026, 11, 27, 0, 1))
        #expect(s.todaySpent == 0)
        #expect(s.todayIndex == 4)
        #expect(s.weekDays == [0, 600, 0, 300, 0, 0, 0])
        #expect(s.budget?.daysLeft == 4)
        #expect(s.budget?.perDay == 7_025)
    }

    @Test func newWeekClearsTheBarsAndKeepsLastWeek() {
        let monday = build().asOf(TestData.date(2026, 11, 30, 8))
        #expect(monday.weekDays == Array(repeating: 0, count: 7))
        #expect(monday.todayIndex == 0)
        #expect(monday.lastWeekTotal == 900)
        #expect(build().asOf(TestData.date(2026, 12, 8, 8)).lastWeekTotal == 0)
    }

    @Test func sameDayIsUnchanged() {
        let s = build()
        #expect(s.asOf(TestData.date(2026, 11, 26, 23)) == s)
    }
}
