import Foundation
import OSLog
import SwiftData
import WidgetKit

/// Keeps the widgets' snapshot current: after any change the app writes
/// `WidgetSnapshot.json` to the App Group and asks WidgetKit to reload.
@MainActor
final class WidgetSync {
    static let shared = WidgetSync()
    private var pending: Task<Void, Never>?

    private init() {}

    /// Coalesces bursts (an import, a save then an undo) into one write.
    func refresh() {
        pending?.cancel()
        pending = Task {
            try? await Task.sleep(for: .milliseconds(300))
            guard !Task.isCancelled else { return }
            writeNow()
        }
    }

    /// Builds and writes the snapshot, then reloads every widget timeline.
    func writeNow(now: Date = .now) {
        let store = DataStore.shared
        // A budget cycle (up to a month back) plus the two 7-day windows before it.
        let since = Calendar.current.date(byAdding: .day, value: -62, to: Calendar.current.startOfDay(for: now)) ?? .distantPast
        let snapshot = WidgetSnapshotBuilder.build(
            entries: store.fetch(Entry.self, #Predicate { $0.deletedAt == nil && $0.date >= since }),
            budgets: store.fetch(Budget.self, #Predicate { $0.deletedAt == nil }),
            categories: store.fetch(ExpenseCategory.self, #Predicate { $0.deletedAt == nil }),
            cycleDay: store.settings.cycleStartDay,
            usage: store.categoryUsage(days: 60, now: now),
            lockEnabled: LockManager.shared.enabled,
            accounts: store.fetch(Account.self, #Predicate { $0.deletedAt == nil }),
            allEntries: store.fetch(Entry.self, #Predicate { $0.deletedAt == nil }),
            now: now)
        do {
            try WidgetSnapshotStore.write(snapshot)
        } catch {
            Logger(subsystem: "com.varunthacker.expy", category: "widgets").error("Widget snapshot not written: \(error)")
            return
        }
        WidgetCenter.shared.reloadAllTimelines()
    }
}
