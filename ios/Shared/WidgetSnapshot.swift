import Foundation

/// The small JSON summary the app writes to the App Group after every change,
/// and the widgets read. All amounts are rupees of my spending (not money
/// spent on others), worked out by the app's own insight code.
struct WidgetSnapshot: Codable, Equatable, Sendable {
    // Today
    var todaySpent = 0.0
    /// Average daily spend over the six days before today; nil when they had none.
    var usualDailySpend: Double?

    // This budget cycle
    var budget: WidgetBudget?
    var pace = WidgetPace(expectedByToday: nil, aheadBy: nil, projectedTotal: 0)

    // This calendar week, Monday first
    /// Seven daily totals, Monday to Sunday.
    var weekDays: [Double] = Array(repeating: 0, count: 7)
    /// 0 = Monday … 6 = Sunday.
    var todayIndex = 0
    var thisWeekTotal = 0.0
    var lastWeekTotal = 0.0

    // Categories
    /// The three biggest categories this cycle, with amounts.
    var topCategories: [WidgetCategory] = []
    /// The four most-used expense categories (last 60 days), for Quick log.
    var quickLog: [WidgetCategory] = []
    /// This cycle's spending for the pie: the four biggest categories, plus
    /// "Other" (id `other`) for the rest.
    var categorySlices: [WidgetCategory] = []

    // Accounts
    /// Every account's balance, in the user's order.
    var accounts: [WidgetAccount] = []

    var lockEnabled = false
    var generatedAt = Date.distantPast

    /// Nothing logged yet (a new install, or the file not written yet).
    var isEmpty: Bool { generatedAt == .distantPast }
}
