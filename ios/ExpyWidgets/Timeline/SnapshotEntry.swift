import WidgetKit

/// One moment on a widget's timeline: the snapshot as it reads at `date`.
struct SnapshotEntry: TimelineEntry {
    let date: Date
    let snapshot: WidgetSnapshot
}
