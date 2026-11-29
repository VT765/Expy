import Foundation
import Testing
@testable import Expy

/// "Spending over time" grouping and the period budget on Analytics.
@MainActor
struct AnalysisSeriesTests {
    private let november = DateRange(start: TestData.date(2026, 11, 1, 0), end: TestData.date(2026, 12, 1, 0), label: "Nov")

    private var entries: [Entry] {
        let others = TestData.entry(999, date: TestData.date(2026, 11, 3))
        others.forOthers = true
        return [
            TestData.entry(100, date: TestData.date(2026, 11, 2)),   // Mon
            TestData.entry(50, date: TestData.date(2026, 11, 8)),    // Sun
            TestData.entry(300, date: TestData.date(2026, 11, 9)),   // next Mon
            TestData.entry(70, kind: .credit, category: "inc_refund", date: TestData.date(2026, 11, 9)),
            others,
        ]
    }

    @Test func dailyHasOneBarPerDay() {
        let s = Analytics.series(entries, range: november, granularity: .day)
        #expect(s.count == 30)
        #expect(s[1].total == 100 && s[8].total == 300)
    }

    @Test func weeklyCountsSevenDaysFromTheStart() {
        let s = Analytics.series(entries, range: november, granularity: .week)
        #expect(s.count == 5)                               // 1–7, 8–14, 15–21, 22–28, 29–30
        #expect(s.first?.start == november.start)
        #expect(s.map(\.total).prefix(2) == [100, 350])    // only my spending
        #expect(s.last?.end == november.end)
        #expect(s.map(\.total).reduce(0, +) == 450)
    }

    @Test func monthlyGroupsAYear() {
        let year = DateRange(start: TestData.date(2026, 1, 1, 0), end: TestData.date(2027, 1, 1, 0), label: "2026")
        let s = Analytics.series(entries, range: year, granularity: .month)
        #expect(s.count == 12)
        #expect(s[10].total == 450)
    }

    @Test func optionsSuitThePeriod() {
        #expect(ChartGranularity.options(for: .week, range: november) == [.day])
        #expect(ChartGranularity.options(for: .month, range: november) == [.day, .week])
        #expect(ChartGranularity.preferred(for: .year, range: november) == .month)
    }

    @Test func budgetScalesToThePeriod() {
        let monthly = Budget(id: "b", categoryId: nil, amountPaise: Money.paise(30_000), updatedAt: .now)
        let now = TestData.date(2026, 11, 16, 0)
        let month = Analytics.periodBudget([monthly], spent: 10_000, kind: .month, range: november, now: now)
        #expect(month?.limit == 30_000)
        #expect(month?.note == nil)
        #expect(month.map { abs(($0.elapsed ?? 0) - 0.5) < 0.01 } == true)
        let year = DateRange(start: TestData.date(2026, 1, 1, 0), end: TestData.date(2027, 1, 1, 0), label: "2026")
        #expect(Analytics.periodBudget([monthly], spent: 0, kind: .year, range: year, now: now)?.limit == 360_000)
        let week = DateRange(start: TestData.date(2026, 11, 16, 0), end: TestData.date(2026, 11, 23, 0), label: "w")
        #expect(Analytics.periodBudget([monthly], spent: 0, kind: .week, range: week, now: now)?.limit == 6_899)
        #expect(Analytics.periodBudget([], spent: 0, kind: .month, range: november, now: now) == nil)
    }

    @Test func pastPeriodsHaveNoPaceMarker() {
        let monthly = Budget(id: "b", categoryId: nil, amountPaise: Money.paise(30_000), updatedAt: .now)
        let b = Analytics.periodBudget([monthly], spent: 0, kind: .month, range: november, now: TestData.date(2026, 12, 5))
        #expect(b?.elapsed == nil)
    }
}
