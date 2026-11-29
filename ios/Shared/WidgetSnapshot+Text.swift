import Foundation

/// The sentences the widgets show, kept here so they're unit-tested with the
/// app (the widget extension has no test target).
extension WidgetSnapshot {
    /// "₹200 less than usual", "₹150 more than usual", "About usual", or nil
    /// when there's nothing to compare with yet.
    var usualComparison: String? {
        guard todaySpent > 0, let usual = usualDailySpend else { return nil }
        let diff = (todaySpent - usual).rounded()
        if abs(diff) < 1 { return "About usual" }
        return "\(Fmt.money(abs(diff))) \(diff < 0 ? "less" : "more") than usual"
    }

    /// True once spending runs more than 1% of the budget ahead of an even spread.
    var isAheadOfPace: Bool {
        guard let budget, let ahead = pace.aheadBy else { return false }
        return ahead > budget.total * 0.01
    }

    /// "On track", "₹2,100 ahead of pace", "₹1,200 over budget", or nil without a budget.
    var paceHeadline: String? {
        guard let budget else { return nil }
        if budget.left < 0 { return "\(Fmt.money(-budget.left)) over budget" }
        if isAheadOfPace, let ahead = pace.aheadBy { return "\(Fmt.money(ahead.rounded())) ahead of pace" }
        return "On track"
    }

    /// "This week ₹4,200 · Last week ₹5,100".
    var weekSummary: String {
        "This week \(Fmt.money(thisWeekTotal)) · Last week \(Fmt.money(lastWeekTotal))"
    }

    /// "Today ₹840 · ₹12.4K left" for the Lock Screen ("Today ₹840" without a budget).
    var lockScreenLine: String {
        let today = "Today \(Fmt.money(todaySpent))"
        guard let budget else { return today }
        let left = budget.left >= 0 ? "₹\(Fmt.compact(budget.left)) left" : "₹\(Fmt.compact(-budget.left)) over"
        return "\(today) · \(left)"
    }

    /// "12 days left · ₹1,030/day" ("1 day left" on the last day).
    var budgetDaysLine: String? {
        guard let budget else { return nil }
        let days = "\(budget.daysLeft) \(budget.daysLeft == 1 ? "day" : "days") left"
        return budget.left > 0 ? "\(days) · \(Fmt.money(budget.perDay))/day" : days
    }
}
