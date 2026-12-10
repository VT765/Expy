import SwiftUI

/// "How much?", today's spending (or, while a sum is typed, the sum:
/// "250 + 120"), and the big rupee amount. Digits come from the calculator
/// pad below the form; empty shows a faint "0".
/// While the note (or the amount for others) is being typed, tapping the
/// amount puts that keyboard away so the pad comes back.
struct AmountHeader: View {
    @Bindable var model: TapModel
    /// Puts away the system keyboard, bringing the number pad back.
    let showPad: () -> Void
    /// Opens the Insights tab.
    let openInsights: () -> Void

    private var isEmpty: Bool { model.amount.isEmpty }

    var body: some View {
        VStack(spacing: 8) {
            VStack(spacing: 2) {
                Text(model.isTransfer ? "How much to move?" : model.credit ? "How much came in?" : "How much?")
                    .font(.app(13, .medium))
                    .foregroundStyle(Theme.sub)
                if AmountCalc.isSum(model.expression) {
                    Text(AmountCalc.display(model.expression))
                        .font(.app(14, .medium))
                        .monospacedDigit()
                        .foregroundStyle(Theme.sub)
                        .lineLimit(1)
                        .minimumScaleFactor(0.6)
                        .frame(minHeight: 22)
                        .accessibilityLabel("Sum: \(AmountCalc.display(model.expression))")
                } else {
                    TodaySpentLine(open: openInsights)
                }
            }
            Button(action: showPad) {
                HStack(alignment: .firstTextBaseline, spacing: 6) {
                    Text((model.credit && model.value > 0 ? "+" : "") + "₹")
                        .font(.app(30, .semibold))
                        .foregroundStyle(isEmpty ? Theme.faint : Theme.sub)
                    Text(isEmpty ? "0" : AmountInput.display(model.amount))
                        .font(.app(56, .bold))
                        .foregroundStyle(isEmpty ? Theme.faint : Theme.ink)
                        .lineLimit(1)
                        // Long amounts shrink smoothly instead of jumping between sizes.
                        .minimumScaleFactor(0.45)
                        // Only the digits that change roll, not the whole number.
                        .contentTransition(.numericText())
                }
                .frame(maxWidth: .infinity)
                .padding(.horizontal, Theme.gutter)
                .animation(.snappy(duration: 0.2), value: model.amount)
                .scaleEffect(model.savePulse ? 0.92 : 1)
                .opacity(model.savePulse ? 0 : 1)
                .contentShape(.rect)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Amount \(Fmt.money(model.value))")
            .accessibilityHint("Type it on the number pad below")
        }
        .padding(.top, 12)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
    }
}
