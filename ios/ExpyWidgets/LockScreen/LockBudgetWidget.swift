import SwiftUI
import WidgetKit

/// Lock Screen circle: how much of this month's budget is used.
struct LockBudgetWidget: Widget {
    let kind = "ExpyLockBudget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: SnapshotProvider()) { entry in
            LockBudgetView(snapshot: entry.snapshot)
                .containerBackground(for: .widget) { Color.clear }
        }
        .configurationDisplayName("Budget used")
        .description("A ring showing how much of this month's budget you've used.")
        .supportedFamilies([.accessoryCircular])
    }
}
