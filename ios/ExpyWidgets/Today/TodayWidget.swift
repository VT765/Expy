import SwiftUI
import WidgetKit

/// Small: today's spending against a usual day, with + to log an expense.
struct TodayWidget: Widget {
    let kind = "ExpyToday"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: SnapshotProvider()) { entry in
            TodayWidgetView(snapshot: entry.snapshot)
                .widgetSurface(.blue)
        }
        .configurationDisplayName("Today")
        .description("What you've spent today, compared with a usual day.")
        .supportedFamilies([.systemSmall])
    }
}

#Preview("Today", as: .systemSmall) {
    TodayWidget()
} timeline: {
    SnapshotEntry(date: .now, snapshot: .sample)
}
