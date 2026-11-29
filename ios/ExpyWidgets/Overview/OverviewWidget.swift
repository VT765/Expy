import SwiftUI
import WidgetKit

/// Large: today, the budget, this week and the top categories together.
struct OverviewWidget: Widget {
    let kind = "ExpyOverview"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: SnapshotProvider()) { entry in
            OverviewWidgetView(snapshot: entry.snapshot)
                .widgetSurface(.teal)
        }
        .configurationDisplayName("Overview")
        .description("Today, your budget, this week and where your money went, all in one place.")
        .supportedFamilies([.systemLarge])
    }
}

#Preview("Overview", as: .systemLarge) {
    OverviewWidget()
} timeline: {
    SnapshotEntry(date: .now, snapshot: .sample)
}
