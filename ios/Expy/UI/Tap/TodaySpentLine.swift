import SwiftData
import SwiftUI

/// "Today ₹1,240 ›" at the top of Home: my spending so far today (not money
/// spent on others, credits or transfers). Tap it to open the
/// Insights tab. Reads only the last two days of entries; moves on at midnight.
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
            HStack(spacing: 5) {
                Text("Today")
                    .foregroundStyle(Theme.sub)
                Text(Fmt.money(spent))
                    .font(.app(14, .semibold))
                    .monospacedDigit()
                    .contentTransition(.numericText())
                Image(systemName: "chevron.right")
                    .font(.app(11, .bold))
                    .foregroundStyle(Theme.faint)
            }
            .font(.app(14, .medium))
            .foregroundStyle(Theme.ink)
            .padding(.horizontal, 14)
            .frame(minHeight: 36)
            .background(Capsule().fill(Theme.card))
            .frame(minHeight: 44)
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .animation(.snappy, value: spent)
        .accessibilityLabel("Spent today \(Fmt.money(spent))")
        .accessibilityHint("Shows spending insights")
        .onReceive(NotificationCenter.default.publisher(for: .NSCalendarDayChanged)) { _ in refreshDay() }
        .onAppear(perform: refreshDay)
    }

    private func refreshDay() { day = .now }

    private func tap() {
        Haptics.selection()
        open()
    }
}
