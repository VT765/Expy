import SwiftUI
import WidgetKit

/// Lock Screen line above the clock: "₹840 today".
struct LockInlineWidget: Widget {
    let kind = "ExpyLockInline"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: SnapshotProvider()) { entry in
            Text("\(Fmt.money(entry.snapshot.todaySpent)) today")
                .accessibilityLabel("Spent today \(Fmt.money(entry.snapshot.todaySpent))")
                .containerBackground(for: .widget) { Color.clear }
                .widgetURL(AppLink.logExpense)
        }
        .configurationDisplayName("Spent today")
        .description("Today's spending in one line above the clock.")
        .supportedFamilies([.accessoryInline])
    }
}
