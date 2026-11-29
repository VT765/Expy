import Foundation

extension WidgetSnapshot {
    /// Monday-first, like the app's `Periods.cal`.
    private static var calendar: Calendar {
        var c = Calendar.current
        c.firstWeekday = 2
        return c
    }

    /// The snapshot as it should read at `date`. When the app hasn't run since
    /// an earlier day, nothing has been spent today yet, and a new week starts
    /// with empty bars (last week's total moves across). Budget figures stay
    /// as written until the app next runs; only the days left move on.
    func asOf(_ date: Date) -> WidgetSnapshot {
        let cal = Self.calendar
        guard !isEmpty, !cal.isDate(date, inSameDayAs: generatedAt), date > generatedAt else { return self }
        var s = self
        s.todaySpent = 0
        let weekday = cal.component(.weekday, from: date)
        s.todayIndex = (weekday + 5) % 7
        if !cal.isDate(date, equalTo: generatedAt, toGranularity: .weekOfYear) {
            let nextWeek = cal.date(byAdding: .weekOfYear, value: 1, to: generatedAt) ?? date
            s.lastWeekTotal = cal.isDate(date, equalTo: nextWeek, toGranularity: .weekOfYear) ? thisWeekTotal : 0
            s.thisWeekTotal = 0
            s.weekDays = Array(repeating: 0, count: 7)
        }
        if let b = budget {
            let passed = cal.dateComponents([.day], from: cal.startOfDay(for: generatedAt), to: cal.startOfDay(for: date)).day ?? 0
            let daysLeft = max(1, b.daysLeft - passed)
            s.budget = WidgetBudget(total: b.total, spent: b.spent, left: b.left, daysLeft: daysLeft,
                                    perDay: (max(0, b.left) / Double(daysLeft)).rounded(.down), status: b.status)
        }
        return s
    }
}
