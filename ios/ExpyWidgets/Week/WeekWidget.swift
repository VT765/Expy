import SwiftUI
import WidgetKit

/// Medium: this week's spending, day by day.
struct WeekWidget: Widget {
    let kind = "ExpyWeek"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: SnapshotProvider()) { entry in
            WeekWidgetView(snapshot: entry.snapshot)
                .widgetSurface(.green)
        }
        .configurationDisplayName("This week")
        .description("Your spending each day this week, next to last week's total.")
        .supportedFamilies([.systemMedium])
    }
}

#Preview("This week", as: .systemMedium) {
    WeekWidget()
} timeline: {
    SnapshotEntry(date: .now, snapshot: .sample)
}
