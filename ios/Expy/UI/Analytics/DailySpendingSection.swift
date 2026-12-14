import Charts
import SwiftUI

/// 4 · My own spending (no shares for others or companies): today, the
/// average a day and the period, with a bar per day against the average.
struct DailySpendingSection: View {
    let stats: Stats
    /// Today's own spending, when the period includes today.
    let today: Double?

    var body: some View {
        AnalyticsCard(title: "My daily spending", caption: "personal only") {
            HStack(alignment: .top, spacing: 18) {
                if let today { figure("Today", today) }
                figure("Avg a day", stats.avgPerDay)
                figure(today == nil ? "Total" : "So far", stats.spent)
            }
            if !stats.buckets.isEmpty {
                chart.padding(.top, 16)
            }
        }
    }

    private func figure(_ title: String, _ value: Double) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title).font(.app(12.5, .medium)).foregroundStyle(Theme.sub)
            Text(Fmt.money(value)).font(.app(22, .semibold)).monospacedDigit()
                .lineLimit(1).minimumScaleFactor(0.6)
                .contentTransition(.numericText())
        }
        .accessibilityElement(children: .combine)
    }

    private var chart: some View {
        let todayStart = Calendar.current.startOfDay(for: .now)
        return Chart {
            ForEach(stats.buckets) { b in
                BarMark(x: .value("Day", b.start, unit: .day), y: .value("Spent", b.total))
                    .foregroundStyle(b.start <= todayStart && todayStart < b.end ? Theme.ink : Theme.sub.opacity(0.45))
                    .clipShape(.rect(cornerRadius: 3))
            }
            if stats.avgPerDay > 0 {
                RuleMark(y: .value("Average", stats.avgPerDay))
                    .foregroundStyle(Theme.faint)
                    .lineStyle(StrokeStyle(lineWidth: 1, dash: [4, 3]))
                    .annotation(position: .top, alignment: .trailing) {
                        Text("avg").font(.app(10, .medium)).foregroundStyle(Theme.sub)
                    }
            }
        }
        .chartYAxis(.hidden)
        .chartXAxis {
            AxisMarks(values: .stride(by: .day, count: 7)) { _ in
                AxisValueLabel(format: .dateTime.day().month(.abbreviated)).font(.app(10))
            }
        }
        .frame(height: 130)
        .accessibilityLabel("Spending each day")
        .accessibilityValue("Average \(Fmt.money(stats.avgPerDay)) a day")
    }
}
