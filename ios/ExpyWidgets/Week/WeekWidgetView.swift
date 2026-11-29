import SwiftUI
import WidgetKit

/// Seven bars Monday to Sunday (today highlighted) and
/// "This week ₹4,200 · Last week ₹5,100".
struct WeekWidgetView: View {
    let snapshot: WidgetSnapshot

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            WidgetTitle(text: "This week", icon: "chart.bar.fill")
            WeekBars(days: snapshot.weekDays, todayIndex: snapshot.todayIndex, height: 62)
                .frame(maxHeight: .infinity, alignment: .bottom)
            Text(snapshot.weekSummary)
                .font(.app(13, .semibold))
                .foregroundStyle(Theme.ink)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }
}
