import Foundation

/// Builds the Home drawer's numbers. Unit-tested.
enum Insights {
    static func snapshot(entries: [Entry], budgets: [Budget], cycleDay: Int, now: Date = .now) -> InsightsSnapshot {
        let cal = Periods.cal
        let today = cal.startOfDay(for: now)
        let tomorrow = cal.date(byAdding: .day, value: 1, to: today)!
        let weekStart = cal.date(byAdding: .day, value: -6, to: today)!
        let previousStart = cal.date(byAdding: .day, value: -13, to: today)!
        let cycle = Periods.range(.month, cycleDay: cycleDay, now: now)

        var s = InsightsSnapshot()
        var byDay: [Date: Int] = [:]
        var todayByCat: [String: Int] = [:]
        var cycleByCat: [String: Int] = [:]
        var todayPaise = 0, weekPaise = 0, previousPaise = 0, cyclePaise = 0, beforeTodayPaise = 0

        for e in entries where e.deletedAt == nil && e.isMySpending {
            let p = e.amountPaise
            let d = e.date
            if d >= today && d < tomorrow {
                todayPaise += p
                s.todayCount += 1
                todayByCat[e.categoryId, default: 0] += p
            }
            if d >= weekStart && d < tomorrow {
                weekPaise += p
                byDay[cal.startOfDay(for: d), default: 0] += p
            } else if d >= previousStart && d < weekStart {
                previousPaise += p
            }
            if cycle.contains(d) {
                cyclePaise += p
                cycleByCat[e.categoryId, default: 0] += p
                if d < today { beforeTodayPaise += p }
            }
        }

        s.today = Money.rupees(todayPaise)
        s.todayTop = todayByCat.max { $0.value < $1.value || ($0.value == $1.value && $0.key > $1.key) }
            .map { CategoryShare(categoryId: $0.key, total: Money.rupees($0.value), share: Double($0.value) / Double(max(todayPaise, 1))) }

        s.week = (0..<7).map { i in
            let day = cal.date(byAdding: .day, value: i, to: weekStart)!
            return DaySpend(day: day, total: Money.rupees(byDay[day] ?? 0), isToday: i == 6)
        }
        s.weekTotal = Money.rupees(weekPaise)
        s.previousWeekTotal = Money.rupees(previousPaise)

        s.cycleLabel = cycle.label
        s.cycleSpent = Money.rupees(cyclePaise)
        s.daysInCycle = Periods.days(cycle.start, cycle.end)
        s.daysElapsed = min(s.daysInCycle, Periods.days(cycle.start, tomorrow))
        s.daysLeft = max(1, Periods.days(today, cycle.end))
        s.categories = cycleByCat.sorted { $0.value > $1.value || ($0.value == $1.value && $0.key < $1.key) }
            .prefix(4)
            .map { CategoryShare(categoryId: $0.key, total: Money.rupees($0.value), share: Double($0.value) / Double(max(cyclePaise, 1))) }

        if let monthly = budgets.first(where: { $0.deletedAt == nil && $0.categoryId == nil && $0.amountPaise > 0 }) {
            s.monthlyBudget = monthly.amount
            // Rounded down to whole rupees, so following it never overshoots.
            s.dailyBudget = (Money.rupees(max(0, monthly.amountPaise - beforeTodayPaise)) / Double(s.daysLeft)).rounded(.down)
        }
        return s
    }
}
