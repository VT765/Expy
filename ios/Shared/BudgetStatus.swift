/// How spending sits against a budget. "Close" starts at 80%, the same point
/// as the budget alerts. Shared with the widgets, which read it from their snapshot.
enum BudgetStatus: String, Codable, Equatable, Sendable {
    case onTrack, close, over

    init(spent: Double, budget: Double) {
        let used = budget > 0 ? spent / budget : 0
        self = used > 1 ? .over : used >= 0.8 ? .close : .onTrack
    }

    var title: String {
        switch self {
        case .onTrack: "On track"
        case .close: "Close to budget"
        case .over: "Over budget"
        }
    }
}
