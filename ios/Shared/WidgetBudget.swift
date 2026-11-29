import Foundation

/// The monthly budget as of the snapshot, for the Budget and Overview widgets.
struct WidgetBudget: Codable, Equatable, Sendable {
    let total: Double
    let spent: Double
    /// Can go below zero once over budget.
    let left: Double
    /// Including today.
    let daysLeft: Int
    /// What's left spread over the days left, whole rupees.
    let perDay: Double
    let status: BudgetStatus
}
