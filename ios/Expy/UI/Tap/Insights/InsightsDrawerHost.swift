import SwiftData
import SwiftUI

/// Reads what the drawer needs and works out its numbers once per data
/// change, so dragging the drawer never recalculates them.
struct InsightsDrawerHost: View {
    let freeSpace: CGFloat
    /// Bumped by "Today: ₹X" to open the drawer fully.
    let openRequest: Int
    /// The last ~5 weeks: covers this budget cycle and the two 7-day windows.
    @Query private var entries: [Entry]
    @Query(filter: #Predicate<Budget> { $0.deletedAt == nil }) private var budgets: [Budget]
    @Query private var settings: [AppSettings]
    @Query(filter: #Predicate<ExpenseCategory> { $0.deletedAt == nil }) private var categories: [ExpenseCategory]
    /// Bumped at midnight so "today" moves on.
    @State private var day = Date.now

    init(freeSpace: CGFloat, openRequest: Int) {
        self.freeSpace = freeSpace
        self.openRequest = openRequest
        let since = Calendar.current.date(byAdding: .day, value: -32, to: Calendar.current.startOfDay(for: .now)) ?? .distantPast
        _entries = Query(filter: #Predicate<Entry> { $0.deletedAt == nil && $0.date >= since })
    }

    var body: some View {
        InsightsDrawer(snapshot: Insights.snapshot(entries: entries, budgets: budgets,
                                                   cycleDay: settings.first?.cycleStartDay ?? 1, now: day),
                       categories: Dictionary(categories.map { ($0.id, $0) }, uniquingKeysWith: { a, _ in a }),
                       freeSpace: freeSpace, openRequest: openRequest)
            .onReceive(NotificationCenter.default.publisher(for: .NSCalendarDayChanged)) { _ in day = .now }
            .onAppear { day = .now }
    }
}
