import SwiftUI
import WidgetKit

/// "Today ₹840" and four category buttons; each opens Tap with that
/// category picked, ready for the amount.
struct QuickLogWidgetView: View {
    let snapshot: WidgetSnapshot

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .firstTextBaseline) {
                WidgetTitle(text: "Quick log", icon: "plus.circle.fill")
                Spacer()
                Text("Today \(Fmt.money(snapshot.todaySpent))")
                    .font(.app(14, .bold))
                    .foregroundStyle(Theme.ink)
                    .widgetAccentable()
                    .accessibilityLabel("Spent today \(Fmt.money(snapshot.todaySpent))")
            }
            HStack(spacing: 8) {
                ForEach(snapshot.quickLog) { c in
                    Link(destination: AppLink.log(categoryId: c.id)) { QuickLogTile(category: c) }
                        .accessibilityLabel("Log \(c.name)")
                }
            }
            .frame(maxHeight: .infinity)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .widgetURL(AppLink.logExpense)
    }
}
