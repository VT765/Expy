import Charts
import SwiftUI

/// Small widget: last 7 days as bars (today highlighted) and the change
/// from the 7 days before.
struct WeekCard: View {
    let snapshot: InsightsSnapshot

    var body: some View {
        WidgetCard(title: "Last 7 days", icon: "chart.bar.fill", tone: .green) {
            BigNumber(value: snapshot.weekTotal, size: 22)
            Chart(snapshot.week) { d in
                BarMark(x: .value("Day", d.day, unit: .day), y: .value("Spent", d.total), width: .ratio(0.6))
                    .foregroundStyle(d.isToday ? Theme.highlight : Theme.chartMuted)
                    .clipShape(.rect(cornerRadii: .init(topLeading: 3, topTrailing: 3)))
                    .accessibilityLabel(d.isToday ? "Today" : d.day.formatted(.dateTime.weekday(.wide)))
                    .accessibilityValue(Fmt.money(d.total))
            }
            .chartXAxis {
                AxisMarks(values: .stride(by: .day)) { v in
                    AxisValueLabel(format: .dateTime.weekday(.narrow), centered: true)
                        .font(.app(10))
                        .foregroundStyle(Theme.sub)
                }
            }
            .chartYAxis(.hidden)
            .frame(minHeight: 54)
            change
        }
    }

    @ViewBuilder private var change: some View {
        if let c = snapshot.weekChange {
            let up = c > 0
            Label {
                Text("\(abs(c), format: .percent.precision(.fractionLength(0))) vs prior week")
            } icon: {
                Image(systemName: up ? "arrow.up.right" : "arrow.down.right")
            }
            .font(.app(11, .semibold))
            .foregroundStyle(up ? Theme.danger : Theme.positive)
            .lineLimit(1)
            .minimumScaleFactor(0.8)
            .accessibilityLabel("\(up ? "Up" : "Down") \(Int((abs(c) * 100).rounded())) percent versus the 7 days before")
        } else {
            Text(snapshot.weekTotal > 0 ? "Nothing the week before" : "No spending this week")
                .font(.app(11)).foregroundStyle(Theme.faint).lineLimit(1)
        }
    }
}
