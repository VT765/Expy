import Charts
import SwiftUI

/// Spending per day, week or month, with the budget for one bar as a dashed
/// rule. With nothing tapped the headline names the peak; tap a bar for its
/// value. Bars over their share of the budget turn red (with a legend icon).
struct SpendingBarChart: View {
    let buckets: [Bucket]
    let granularity: ChartGranularity
    /// The period's budget for one day; nil without a budget.
    let budgetPerDay: Double?
    @Binding var selectedBar: Date?

    private var selected: Bucket? {
        guard let selectedBar else { return nil }
        return buckets.first { selectedBar >= $0.start && selectedBar < $0.end }
    }

    /// Bars are categories (one per bucket, keyed by position), so each bar
    /// sits exactly on its own label whatever the grouping.
    private func key(_ i: Int) -> String { "b\(i)" }

    private var selectedKey: Binding<String?> {
        Binding(get: { selected.flatMap { s in buckets.firstIndex { $0.id == s.id } }.map(key) },
                set: { k in selectedBar = k.flatMap { k in buckets.indices.first { key($0) == k } }.map { buckets[$0].start } })
    }

    private var peak: Bucket? { buckets.max { $0.total < $1.total }.flatMap { $0.total > 0 ? $0 : nil } }

    /// Budget for a typical bar: a day, a week or an average month.
    private var barBudget: Double? {
        guard let budgetPerDay, budgetPerDay > 0 else { return nil }
        return switch granularity {
        case .day: budgetPerDay
        case .week: budgetPerDay * 7
        case .month: budgetPerDay * 365.25 / 12
        }
    }

    private var labelEvery: Int {
        let fits = switch granularity {
        case .day: 7
        case .week: 6
        case .month: 12
        }
        return max(1, Int((Double(buckets.count) / Double(fits)).rounded(.up)))
    }

    var body: some View {
        let sel = selected
        VStack(alignment: .leading, spacing: 8) {
            VStack(alignment: .leading, spacing: 2) {
                Text(sel?.long ?? peak.map { "Highest · \($0.long)" } ?? "No spending")
                    .font(.tFootnote).foregroundStyle(Theme.sub)
                    .contentTransition(.opacity)
                Text(Fmt.money((sel ?? peak)?.total ?? 0)).font(.tHeadline)
                    .contentTransition(.numericText())
            }
            .accessibilityElement(children: .combine)
            Chart {
                ForEach(Array(buckets.enumerated()), id: \.element.id) { i, b in
                    BarMark(x: .value("Period", key(i)), y: .value("Spent", b.total), width: barWidth)
                        .cornerRadius(4, style: .continuous)
                        .foregroundStyle(color(for: b, selected: sel))
                        .annotation(position: .top, spacing: 4) { BarValueBadge(total: b.total, visible: sel?.id == b.id) }
                        .accessibilityLabel(b.long)
                        .accessibilityValue(isOver(b) ? "\(Fmt.money(b.total)), over budget" : Fmt.money(b.total))
                }
                if let barBudget {
                    // A threshold, so dashed; neutral, since the line itself isn't good or bad.
                    RuleMark(y: .value("Budget", barBudget))
                        .lineStyle(StrokeStyle(lineWidth: 1, dash: [4, 4]))
                        .foregroundStyle(Theme.sub)
                        .accessibilityHidden(true)
                }
            }
            .chartXSelection(value: selectedKey)
            .chartXAxis {
                // A category axis labels every bar, so thin them out here.
                AxisMarks { v in
                    if let k = v.as(String.self), let i = buckets.indices.first(where: { key($0) == k }), i % labelEvery == 0 {
                        AxisValueLabel(collisionResolution: .disabled) {
                            Text(axisLabel(buckets[i])).font(.app(10)).foregroundStyle(Theme.sub).fixedSize()
                        }
                    }
                }
            }
            .chartYAxis {
                AxisMarks(position: .trailing, values: .automatic(desiredCount: 3)) { v in
                    AxisGridLine(stroke: StrokeStyle(lineWidth: 0.5)).foregroundStyle(Theme.well)
                    AxisValueLabel {
                        if let d = v.as(Double.self) { Text(Fmt.compact(d)).font(.app(10)).foregroundStyle(Theme.faint) }
                    }
                }
            }
            .frame(height: 180)
            // Legend below the plot, so labels never sit on the bars.
            if let barBudget {
                HStack(spacing: 16) {
                    ReferenceLineKey(title: "\(budgetName) \(Fmt.money(barBudget.rounded()))", dashed: true)
                    if buckets.contains(where: isOver) {
                        Label("Over budget", systemImage: "exclamationmark.triangle.fill")
                            .font(.tFootnote).foregroundStyle(Theme.sub)
                            .labelStyle(OverBudgetLegendStyle())
                    }
                }
            }
        }
    }

    private var budgetName: String {
        switch granularity {
        case .day: "Daily budget"
        case .week: "Weekly budget"
        case .month: "Monthly budget"
        }
    }

    private func axisLabel(_ b: Bucket) -> String {
        if granularity == .day && buckets.count <= 7 { return b.start.formatted(.dateTime.weekday(.abbreviated)) }
        if granularity == .month && buckets.count > 12 { return b.start.formatted(.dateTime.month(.narrow)) }
        return b.short
    }

    /// Wide bars when there are few, thinner when there are many.
    private var barWidth: MarkDimension { buckets.count <= 12 ? .fixed(20) : .ratio(0.62) }

    /// Over the budget for this bar's own number of days (a clipped week counts its days only).
    private func isOver(_ b: Bucket) -> Bool {
        guard let budgetPerDay, budgetPerDay > 0 else { return false }
        return b.total > budgetPerDay * Double(Periods.days(b.start, b.end))
    }

    /// Over-budget bars wear the status red (with the legend's icon); a tap
    /// highlights one bar and mutes the rest.
    private func color(for b: Bucket, selected: Bucket?) -> Color {
        if let selected { return selected.id == b.id ? Theme.highlight : Theme.chartMuted }
        return isOver(b) ? Theme.danger : Theme.highlight.opacity(0.85)
    }
}
