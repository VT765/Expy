import SwiftUI
import WidgetKit

/// Small: what's left of the monthly budget, with a ring.
struct BudgetWidget: Widget {
    let kind = "ExpyBudget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: SnapshotProvider()) { entry in
            BudgetWidgetView(snapshot: entry.snapshot)
                .widgetSurface(.violet)
        }
        .configurationDisplayName("Budget")
        .description("How much of this month's budget is left, and what you can spend each day.")
        .supportedFamilies([.systemSmall])
    }
}

#Preview("Budget", as: .systemSmall) {
    BudgetWidget()
} timeline: {
    SnapshotEntry(date: .now, snapshot: .sample)
}
