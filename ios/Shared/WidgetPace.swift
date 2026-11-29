import Foundation

/// How this cycle's spending is tracking, for the Pace widget.
struct WidgetPace: Codable, Equatable, Sendable {
    /// Where spending would be by the end of today if the budget were spread
    /// evenly; nil without a budget.
    let expectedByToday: Double?
    /// Spent minus expected: positive = ahead of pace (spending faster),
    /// negative = behind. Nil without a budget.
    let aheadBy: Double?
    /// Today's pace carried to the end of the cycle.
    let projectedTotal: Double
}
