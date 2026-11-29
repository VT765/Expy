import Foundation

/// How "Spending over time" groups a period: one bar per day, week or month.
enum ChartGranularity: String, CaseIterable, Identifiable {
    case day, week, month
    var id: String { rawValue }

    var title: String {
        switch self {
        case .day: "Daily"
        case .week: "Weekly"
        case .month: "Monthly"
        }
    }

    /// The groupings that make sense for a period: at least two bars and no
    /// more than about 62, so every bar stays tappable.
    static func options(for kind: PeriodKind, range: DateRange) -> [ChartGranularity] {
        switch kind {
        case .week, .today: return [.day]
        case .month: return [.day, .week]
        case .year, .all: return [.week, .month]
        case .custom:
            let days = Periods.days(range.start, range.end)
            var out: [ChartGranularity] = []
            if days <= 62 { out.append(.day) }
            if days >= 14 && days <= 62 * 7 { out.append(.week) }
            if days >= 60 { out.append(.month) }
            return out.isEmpty ? [.day] : out
        }
    }

    /// The grouping shown first for a period.
    static func preferred(for kind: PeriodKind, range: DateRange) -> ChartGranularity {
        let options = options(for: kind, range: range)
        switch kind {
        case .year: return .month
        case .custom: return options.contains(.day) ? .day : options.contains(.week) ? .week : .month
        default: return options.first ?? .day
        }
    }
}
