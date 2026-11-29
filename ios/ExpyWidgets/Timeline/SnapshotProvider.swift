import WidgetKit

/// Feeds every Expy widget from the snapshot the app writes to the App Group.
/// The app reloads the widgets after each change; between changes the
/// timeline turns over at midnight (today resets) and refreshes every 30 minutes.
struct SnapshotProvider: TimelineProvider {
    static let refreshInterval: TimeInterval = 30 * 60

    func placeholder(in context: Context) -> SnapshotEntry {
        SnapshotEntry(date: .now, snapshot: .sample)
    }

    func getSnapshot(in context: Context, completion: @escaping (SnapshotEntry) -> Void) {
        // The widget gallery shows sample figures until the app has written real ones.
        let stored = WidgetSnapshotStore.read()
        let snapshot = context.isPreview && (stored?.isEmpty ?? true) ? .sample : (stored ?? WidgetSnapshot())
        completion(SnapshotEntry(date: .now, snapshot: snapshot.asOf(.now)))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<SnapshotEntry>) -> Void) {
        completion(Self.timeline(snapshot: WidgetSnapshotStore.read() ?? WidgetSnapshot(), now: .now))
    }

    /// Now, plus an entry at the next midnight so "today" starts again even if
    /// the app hasn't run; WidgetKit asks again in 30 minutes.
    static func timeline(snapshot: WidgetSnapshot, now: Date, calendar: Calendar = .current) -> Timeline<SnapshotEntry> {
        let midnight = calendar.date(byAdding: .day, value: 1, to: calendar.startOfDay(for: now)) ?? now
        let entries = [SnapshotEntry(date: now, snapshot: snapshot.asOf(now)),
                       SnapshotEntry(date: midnight, snapshot: snapshot.asOf(midnight))]
        return Timeline(entries: entries, policy: .after(now.addingTimeInterval(refreshInterval)))
    }
}
