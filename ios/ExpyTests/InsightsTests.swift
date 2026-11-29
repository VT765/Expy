import Foundation
import Testing
@testable import Expy

@MainActor
struct InsightsTests {
    // Wednesday 25 Nov 2026, cycle starts on the 1st.
    private let now = TestData.date(2026, 11, 25, 18)

    private func budget(_ amount: Double, category: String? = nil) -> Budget {
        Budget(id: UUID().uuidString, categoryId: category, amountPaise: Money.paise(amount), updatedAt: now)
    }

    @Test func todayTotalsCountAndTopCategory() {
        let entries = [
            TestData.entry(120, category: "cat_food", date: TestData.date(2026, 11, 25, 9)),
            TestData.entry(80, category: "cat_food", date: TestData.date(2026, 11, 25, 13)),
            TestData.entry(150, category: "cat_transport", date: TestData.date(2026, 11, 25, 14)),
            TestData.entry(500, kind: .credit, category: "inc_salary", date: TestData.date(2026, 11, 25, 10)),
            TestData.entry(999, category: "cat_food", date: TestData.date(2026, 11, 24, 23)),
        ]
        let s = Insights.snapshot(entries: entries, budgets: [], cycleDay: 1, now: now)
        #expect(s.today == 350)
        #expect(s.todayCount == 3)
        #expect(s.todayTop?.categoryId == "cat_food")
        #expect(s.todayTop?.total == 200)
    }

    @Test func spendingForOthersIsLeftOut() {
        let mine = TestData.entry(100, date: TestData.date(2026, 11, 25, 9))
        let theirs = TestData.entry(400, date: TestData.date(2026, 11, 25, 10))
        theirs.forOthers = true
        let s = Insights.snapshot(entries: [mine, theirs], budgets: [], cycleDay: 1, now: now)
        #expect(s.today == 100)
        #expect(s.cycleSpent == 100)
    }

    @Test func sevenDaysEndTodayAndCompareWithTheWeekBefore() {
        let entries = [
            TestData.entry(100, date: TestData.date(2026, 11, 19)), // first of the 7 days
            TestData.entry(200, date: TestData.date(2026, 11, 25)), // today
            TestData.entry(150, date: TestData.date(2026, 11, 18)), // previous 7 days
            TestData.entry(50, date: TestData.date(2026, 11, 12)),  // previous 7 days, first day
            TestData.entry(999, date: TestData.date(2026, 11, 11)), // outside both
        ]
        let s = Insights.snapshot(entries: entries, budgets: [], cycleDay: 1, now: now)
        #expect(s.week.count == 7)
        #expect(s.week.last?.isToday == true)
        #expect(s.week.last?.total == 200)
        #expect(s.week.first?.total == 100)
        #expect(s.weekTotal == 300)
        #expect(s.previousWeekTotal == 200)
        #expect(s.weekChange == 0.5)
    }

    @Test func noPreviousWeekMeansNoChange() {
        let s = Insights.snapshot(entries: [TestData.entry(100, date: now)], budgets: [], cycleDay: 1, now: now)
        #expect(s.weekChange == nil)
    }

    @Test func dailyBudgetSpreadsWhatWasLeftThisMorning() {
        // ₹30,000 for November; ₹12,000 spent before today; 6 days left (25th–30th).
        let entries = [
            TestData.entry(12_000, date: TestData.date(2026, 11, 3)),
            TestData.entry(1_000, date: TestData.date(2026, 11, 25, 9)),
        ]
        let s = Insights.snapshot(entries: entries, budgets: [budget(30_000), budget(5_000, category: "cat_food")], cycleDay: 1, now: now)
        #expect(s.monthlyBudget == 30_000)
        #expect(s.daysLeft == 6)
        #expect(s.dailyBudget == 3_000)
        #expect(s.dailyStatus == .onTrack)
        #expect(s.cycleSpent == 13_000)
        #expect(s.monthlyStatus == .onTrack)
    }

    @Test func noMonthlyBudgetMeansNoDailyBudget() {
        let s = Insights.snapshot(entries: [], budgets: [budget(5_000, category: "cat_food")], cycleDay: 1, now: now)
        #expect(s.monthlyBudget == nil)
        #expect(s.dailyBudget == nil)
        #expect(s.monthlyStatus == nil)
        #expect(!s.hasSpending)
        #expect(s.todayTop == nil)
    }

    @Test func paceAndProjection() {
        // ₹2,500 over the 25 days so far of a 30-day November.
        let s = Insights.snapshot(entries: [TestData.entry(2_500, date: TestData.date(2026, 11, 10))], budgets: [], cycleDay: 1, now: now)
        #expect(s.daysElapsed == 25)
        #expect(s.daysInCycle == 30)
        #expect(s.avgPerDay == 100)
        #expect(s.projected == 3_000)
    }

    @Test func budgetStatusThresholds() {
        #expect(BudgetStatus(spent: 79, budget: 100) == .onTrack)
        #expect(BudgetStatus(spent: 80, budget: 100) == .close)
        #expect(BudgetStatus(spent: 100, budget: 100) == .close)
        #expect(BudgetStatus(spent: 101, budget: 100) == .over)
    }

    @Test func drawerSnapsToTheNearestHeight() {
        let m = DrawerMetrics(container: 600, freeSpace: 200, firstRow: 150)
        #expect(m.peek == 180)
        #expect(m.half == 300) // peek + 120 beats header + row + 20 (234)
        #expect(m.full == 544)
        #expect(m.target(projected: 200) == .peek)
        #expect(m.target(projected: 330) == .half)
        #expect(m.target(projected: 900) == .full)
        #expect(m.opening(240) == 0.5)
        #expect(!DrawerMetrics(container: 600, freeSpace: 40, firstRow: 150).isAvailable)
    }
}
