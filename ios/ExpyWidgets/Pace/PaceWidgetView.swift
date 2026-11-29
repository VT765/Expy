import SwiftUI
import WidgetKit

/// "On track" / "₹2,100 ahead of pace", a bar with a tick where spending
/// should be today, and "At this rate: ₹31,800".
struct PaceWidgetView: View {
    let snapshot: WidgetSnapshot

    private var headlineColor: Color {
        guard let budget = snapshot.budget else { return Theme.ink }
        if budget.left < 0 { return Theme.danger }
        return snapshot.isAheadOfPace ? Theme.warning : Theme.positive
    }

    private var headlineIcon: String {
        guard let budget = snapshot.budget else { return "speedometer" }
        if budget.left < 0 { return BudgetStatus.over.icon }
        return snapshot.isAheadOfPace ? "hare.fill" : "checkmark.circle.fill"
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            WidgetTitle(text: "Pace this month", icon: "speedometer")
            if let budget = snapshot.budget, let headline = snapshot.paceHeadline {
                Label(headline, systemImage: headlineIcon)
                    .font(.app(19, .bold))
                    .foregroundStyle(headlineColor)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                    .widgetAccentable()
                VStack(alignment: .leading, spacing: 4) {
                    WidgetBar(fraction: budget.total > 0 ? budget.spent / budget.total : 0,
                              color: snapshot.isAheadOfPace && budget.left >= 0 ? Theme.warning : budget.status.color,
                              marker: snapshot.pace.expectedByToday.map { budget.total > 0 ? $0 / budget.total : 0 })
                    if let expected = snapshot.pace.expectedByToday {
                        Text("Spent \(Fmt.money(budget.spent)) · Even pace by today \(Fmt.money(expected))")
                            .font(.app(11))
                            .foregroundStyle(Theme.sub)
                            .lineLimit(1)
                            .minimumScaleFactor(0.8)
                            .accessibilityLabel("\(Fmt.money(budget.spent)) spent. Spread evenly, you'd be at \(Fmt.money(expected)) by today.")
                    }
                }
                Spacer(minLength: 0)
                HStack(alignment: .firstTextBaseline) {
                    Text("At this rate: \(Fmt.money(snapshot.pace.projectedTotal))")
                        .font(.app(14, .semibold))
                        .foregroundStyle(snapshot.pace.projectedTotal > budget.total ? Theme.danger : Theme.ink)
                    Spacer()
                    Text("Budget \(Fmt.money(budget.total))")
                        .font(.app(12))
                        .foregroundStyle(Theme.sub)
                }
            } else {
                Text("At this rate: \(Fmt.money(snapshot.pace.projectedTotal))")
                    .font(.app(19, .bold))
                    .foregroundStyle(Theme.ink)
                    .widgetAccentable()
                Spacer(minLength: 0)
                Link(destination: AppLink.settings) {
                    Label("Set a budget to see your pace", systemImage: "chart.pie")
                        .font(.app(13, .semibold))
                        .foregroundStyle(Theme.highlight)
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .accessibilityElement(children: snapshot.budget == nil ? .contain : .combine)
    }
}
