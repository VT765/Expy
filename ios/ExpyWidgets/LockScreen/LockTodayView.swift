import SwiftUI
import WidgetKit

/// "Today ₹840 · ₹12.4K left", then the days left and per-day allowance.
struct LockTodayView: View {
    let snapshot: WidgetSnapshot

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(snapshot.lockScreenLine)
                .font(.app(15, .bold))
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .widgetAccentable()
            Text(snapshot.budgetDaysLine ?? "No budget set")
                .font(.app(13))
                .lineLimit(2)
                .minimumScaleFactor(0.8)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }
}
