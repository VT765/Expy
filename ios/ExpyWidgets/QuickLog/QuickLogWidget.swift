import SwiftUI
import WidgetKit

/// Medium: one-tap buttons for the most-used categories.
struct QuickLogWidget: Widget {
    let kind = "ExpyQuickLog"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: SnapshotProvider()) { entry in
            QuickLogWidgetView(snapshot: entry.snapshot)
                .widgetSurface(.blue)
        }
        .configurationDisplayName("Quick log")
        .description("Log an expense in your most-used categories with one tap.")
        .supportedFamilies([.systemMedium])
    }
}

#Preview("Quick log", as: .systemMedium) {
    QuickLogWidget()
} timeline: {
    SnapshotEntry(date: .now, snapshot: .sample)
}
