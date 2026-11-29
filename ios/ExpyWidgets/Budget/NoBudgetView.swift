import SwiftUI
import WidgetKit

/// No monthly budget yet: tap to set one in Settings.
struct NoBudgetView: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            WidgetTitle(text: "Budget")
            Spacer(minLength: 0)
            Image(systemName: "chart.pie")
                .font(.app(26, .semibold))
                .foregroundStyle(Theme.highlight)
                .widgetAccentable()
                .accessibilityHidden(true)
            Text("Set a budget")
                .font(.app(17, .bold))
                .foregroundStyle(Theme.ink)
            Text("See what's left each day")
                .font(.app(12))
                .foregroundStyle(Theme.sub)
                .lineLimit(2)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .accessibilityElement(children: .combine)
        .accessibilityHint("Opens Settings")
        .widgetURL(AppLink.settings)
    }
}
