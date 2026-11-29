import Foundation

/// My spending against the overall budget for the period on screen. The
/// budget is monthly; weeks, years and custom ranges get a pro-rated share.
struct PeriodBudget: Equatable {
    let limit: Double
    let spent: Double
    /// How much of the period has gone by (0…1); nil when it isn't the current period.
    let elapsed: Double?
    /// How the limit was worked out, when it isn't simply the monthly budget.
    let note: String?

    var remaining: Double { limit - spent }
    var used: Double { limit > 0 ? spent / limit : 0 }
    var status: BudgetStatus { BudgetStatus(spent: spent, budget: limit) }
    /// Budget for one day of this period, for the chart's reference line.
    let perDay: Double
}
