import SwiftUI

/// Widget headline number: large, bold, rounded digits that roll on change.
struct BigNumber: View {
    let value: Double
    var size = 28.0
    var color = Theme.ink

    var body: some View {
        Text(Fmt.money(value))
            .font(.app(size, .bold))
            .monospacedDigit()
            .foregroundStyle(color)
            .lineLimit(1)
            .minimumScaleFactor(0.6)
            .contentTransition(.numericText(value: value))
    }
}
