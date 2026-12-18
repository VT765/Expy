/// Bottom bar tabs, in swipe order: History · Home · Insights · Profile.
enum AppTab: Int, CaseIterable, Hashable {
    case history, tap, insights, profile

    var title: String {
        switch self {
        case .history: "History"
        case .tap: "Home"
        case .insights: "Insights"
        case .profile: "Profile"
        }
    }

    var icon: String {
        switch self {
        case .history: "list.bullet"
        case .tap: "house"
        case .insights: "chart.line.uptrend.xyaxis"
        case .profile: "person.crop.circle"
        }
    }
}
