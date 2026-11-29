import SwiftUI
import WidgetKit

/// Medium: is this month's spending on track for the budget?
struct PaceWidget: Widget {
    let kind = "ExpyPace"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: SnapshotProvider()) { entry in
            PaceWidgetView(snapshot: entry.snapshot)
                .widgetSurface(.amber)
        }
        .configurationDisplayName("Pace")
        .description("Whether this month's spending is on track, and where it's heading.")
        .supportedFamilies([.systemMedium])
    }
}

#Preview("Pace", as: .systemMedium) {
    PaceWidget()
} timeline: {
    SnapshotEntry(date: .now, snapshot: .sample)
}
