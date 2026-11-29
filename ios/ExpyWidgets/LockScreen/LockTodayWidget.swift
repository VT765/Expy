import SwiftUI
import WidgetKit

/// Lock Screen rectangle: today's spending and what's left of the budget.
struct LockTodayWidget: Widget {
    let kind = "ExpyLockToday"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: SnapshotProvider()) { entry in
            LockTodayView(snapshot: entry.snapshot)
                .containerBackground(for: .widget) { Color.clear }
                .widgetURL(AppLink.logExpense)
        }
        .configurationDisplayName("Today and budget")
        .description("What you've spent today and how much of your budget is left.")
        .supportedFamilies([.accessoryRectangular])
    }
}
