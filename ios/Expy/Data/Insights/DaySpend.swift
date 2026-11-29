import Foundation

/// My spending on one day, for the 7-day chart.
struct DaySpend: Equatable, Identifiable, Sendable {
    let day: Date
    let total: Double
    let isToday: Bool
    var id: Date { day }
}
