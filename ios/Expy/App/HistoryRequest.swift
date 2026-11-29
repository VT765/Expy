import Foundation

/// History opened from elsewhere (an Analytics category): one category's
/// expenses over the same period. Week and month map onto History's own
/// pills (and ‹ › offset); a year or custom range becomes a date filter on "All".
struct HistoryRequest: Equatable {
    let categoryId: String
    let forWhom: ForWhom
    /// History's range pill: "week", "month" or "all".
    let range: String
    let offset: Int
    var from: Date?
    var to: Date?
    /// Tapping the same category twice still counts as a new request.
    let id = UUID()

    init(categoryId: String, forWhom: ForWhom, kind: PeriodKind, offset: Int, period: DateRange) {
        self.categoryId = categoryId
        self.forWhom = forWhom
        switch kind {
        case .week, .month:
            range = kind.rawValue
            self.offset = offset
        default:
            range = PeriodKind.all.rawValue
            self.offset = 0
            from = period.start
            // History's "to" date is inclusive: the last day of the period.
            to = Calendar.current.date(byAdding: .day, value: -1, to: period.end)
        }
    }

    /// The filters History applies.
    var filters: HistoryFilters {
        HistoryFilters(categoryIds: [categoryId], kind: .expense, forWhom: forWhom, from: from, to: to)
    }
}
