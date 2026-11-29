/// The half-open drawer's pages, in swipe order.
enum InsightsPage: Int, CaseIterable, Hashable, Sendable {
    case today, week, budget, pace

    var name: String {
        switch self {
        case .today: "Today"
        case .week: "Last 7 days"
        case .budget: "Budget"
        case .pace: "Pace"
        }
    }
}
