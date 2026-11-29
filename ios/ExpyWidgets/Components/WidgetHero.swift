import SwiftUI
import WidgetKit

/// The one big bold number a widget is read for ("₹840").
struct WidgetHero: View {
    let amount: Double
    var size = 30.0
    var color = Theme.ink

    var body: some View {
        Text(Fmt.money(amount))
            .font(.app(size, .bold))
            .monospacedDigit()
            .foregroundStyle(color)
            .lineLimit(1)
            .minimumScaleFactor(0.5)
            .contentTransition(.numericText(value: amount))
            .widgetAccentable()
    }
}
