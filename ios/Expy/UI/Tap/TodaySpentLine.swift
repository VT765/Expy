import SwiftData
import SwiftUI

/// "Today: ₹1,240 ›" under "How much?": my spending so far today (not money
/// spent on others, credits or transfers). Tap it to open the insights
/// drawer. Reads only the last two days of entries; moves on at midnight.
struct TodaySpentLine: View {
    let open: () -> Void
    @Query private var entries: [Entry]
    @State private var day = Date.now

    init(open: @escaping () -> Void) {
        self.open = open
        let since = Calendar.current.date(byAdding: .day, value: -1, to: Calendar.current.startOfDay(for: .now)) ?? .distantPast
        _entries = Query(filter: #Predicate<Entry> { $0.deletedAt == nil && $0.date >= since })
    }

    private var spent: Double {
        let start = Calendar.current.startOfDay(for: day)
        let end = Calendar.current.date(byAdding: .day, value: 1, to: start) ?? start
        return Analytics.spent(entries, in: DateRange(start: start, end: end, label: ""))
    }

    var body: some View {
        Button(action: tap) {
            HStack(spacing: 3) {
                Text("Today: \(Fmt.money(spent))")
                    .monospacedDigit()
                    .contentTransition(.numericText())
                Image(systemName: "chevron.right").font(.app(9, .bold))
            }
            .font(.app(12, .medium))
            .foregroundStyle(Theme.faint)
            .padding(.horizontal, 10)
            .frame(minHeight: 24)
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .animation(.snappy, value: spent)
        .accessibilityLabel("Spent today \(Fmt.money(spent))")
        .accessibilityHint("Shows spending insights")
            .onReceive(NotificationCenter.default.publisher(for: .NSCalendarDayChanged)) { _ in day = .now }
            .onAppear { day = .now }
    }

    private func tap() {
        Haptics.selection()
        open()
    }
}
