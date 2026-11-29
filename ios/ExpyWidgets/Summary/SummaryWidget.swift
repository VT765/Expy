import SwiftUI
import WidgetKit

/// Small and medium: today, this week, cash and bank balances, and this
/// month's spending by category, all in one glance.
struct SummaryWidget: Widget {
    let kind = "ExpySummary"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: SnapshotProvider()) { entry in
            SummaryWidgetView(snapshot: entry.snapshot)
                .widgetSurface(.teal)
        }
        .configurationDisplayName("Summary")
        .description("Today, this week, your cash and bank balances, and where your money went this month.")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}

#Preview("Summary small", as: .systemSmall) {
    SummaryWidget()
} timeline: {
    SnapshotEntry(date: .now, snapshot: .sample)
}

#Preview("Summary medium", as: .systemMedium) {
    SummaryWidget()
} timeline: {
    SnapshotEntry(date: .now, snapshot: .sample)
}
