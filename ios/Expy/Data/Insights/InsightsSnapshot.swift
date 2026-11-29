import Foundation

/// Everything the Home insights drawer shows, worked out once from entries
/// and the monthly budget (never per drag frame). "Spending" is my spending
/// only: expenses not marked for others, like the rest of the app.
struct InsightsSnapshot: Equatable, Sendable {
    // Today
    var today = 0.0
    var todayCount = 0
    var todayTop: CategoryShare?

    // Last 7 days (oldest first, today last) and the 7 before them.
    var week: [DaySpend] = []
    var weekTotal = 0.0
    var previousWeekTotal = 0.0
    /// nil when the previous 7 days had no spending to compare with.
    var weekChange: Double? { previousWeekTotal > 0 ? (weekTotal - previousWeekTotal) / previousWeekTotal : nil }

    // This budget cycle
    var cycleLabel = ""
    var cycleSpent = 0.0
    var daysElapsed = 1
    var daysInCycle = 30
    /// Including today.
    var daysLeft = 1
    var categories: [CategoryShare] = []
    /// Whole rupees, like the budget figures.
    var avgPerDay: Double { (cycleSpent / Double(max(daysElapsed, 1))).rounded() }
    /// Today's pace carried to the end of the cycle.
    var projected: Double { (cycleSpent / Double(max(daysElapsed, 1)) * Double(daysInCycle)).rounded() }
    /// Where spending would be by the end of today if the monthly budget were
    /// spread evenly over the cycle; nil without a budget.
    var expectedByToday: Double? {
        monthlyBudget.map { ($0 * Double(daysElapsed) / Double(max(daysInCycle, 1))).rounded() }
    }

    /// The overall monthly budget, if one is set.
    var monthlyBudget: Double?
    /// What's left of the monthly budget at the start of today, spread over
    /// the days left (today included). No separate daily budget is stored.
    var dailyBudget: Double?

    var monthlyStatus: BudgetStatus? { monthlyBudget.map { BudgetStatus(spent: cycleSpent, budget: $0) } }
    var dailyStatus: BudgetStatus? { dailyBudget.map { BudgetStatus(spent: today, budget: $0) } }
    var hasSpending: Bool { cycleSpent > 0 || weekTotal > 0 || previousWeekTotal > 0 }
}
