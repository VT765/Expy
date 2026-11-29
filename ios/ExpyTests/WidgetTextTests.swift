import Foundation
import Testing
@testable import Expy

/// The sentences the widgets show.
struct WidgetTextTests {
    private func snapshot(today: Double = 840, usual: Double? = 1_040, budget: WidgetBudget? = nil,
                          aheadBy: Double? = nil) -> WidgetSnapshot {
        var s = WidgetSnapshot()
        s.todaySpent = today
        s.usualDailySpend = usual
        s.budget = budget
        s.pace = WidgetPace(expectedByToday: aheadBy.map { _ in 19_700 }, aheadBy: aheadBy, projectedTotal: 31_800)
        s.thisWeekTotal = 4_200
        s.lastWeekTotal = 5_100
        return s
    }

    private func budget(left: Double = 12_400, daysLeft: Int = 12) -> WidgetBudget {
        WidgetBudget(total: 30_000, spent: 30_000 - left, left: left, daysLeft: daysLeft, perDay: 1_030,
                     status: left < 0 ? .over : .onTrack)
    }

    @Test func comparesTodayWithUsual() {
        #expect(snapshot().usualComparison == "₹200 less than usual")
        #expect(snapshot(today: 1_190).usualComparison == "₹150 more than usual")
        #expect(snapshot(today: 1_040).usualComparison == "About usual")
        #expect(snapshot(today: 0).usualComparison == nil)
        #expect(snapshot(usual: nil).usualComparison == nil)
    }

    @Test func paceHeadline() {
        #expect(snapshot().paceHeadline == nil)
        #expect(snapshot(budget: budget(), aheadBy: -2_100).paceHeadline == "On track")
        #expect(snapshot(budget: budget(), aheadBy: 200).paceHeadline == "On track")      // under 1% of the budget
        #expect(snapshot(budget: budget(), aheadBy: 2_100).paceHeadline == "₹2,100 ahead of pace")
        #expect(snapshot(budget: budget(left: -1_200), aheadBy: 9_000).paceHeadline == "₹1,200 over budget")
    }

    @Test func weekAndBudgetLines() {
        #expect(snapshot().weekSummary == "This week ₹4,200 · Last week ₹5,100")
        #expect(snapshot(budget: budget()).budgetDaysLine == "12 days left · ₹1,030/day")
        #expect(snapshot(budget: budget(daysLeft: 1)).budgetDaysLine == "1 day left · ₹1,030/day")
        #expect(snapshot(budget: budget(left: -500)).budgetDaysLine == "12 days left")
    }

    @Test func linksOpenTheRightPlaces() {
        #expect(AppLink.logExpense.absoluteString == "expy://add")
        #expect(AppLink.log(categoryId: "cat_food").absoluteString == "expy://add?cat=cat_food")
        #expect(AppLink.settings.host() == "settings")
        #expect(Prefill(url: AppLink.log(categoryId: "cat_food"))?.category == "cat_food")
    }
}
