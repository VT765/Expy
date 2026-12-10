import SwiftUI

/// The calculator pad's Save key: "Save" with the total under it, a tick
/// once saved, and greyed out until there's something to save.
struct CalcSaveKey: View {
    let amount: Double
    let justSaved: Bool
    let height: Double
    let action: () -> Void
    @Environment(\.isEnabled) private var isEnabled

    var body: some View {
        Button(action: action) {
            VStack(spacing: 0) {
                if justSaved {
                    Image(systemName: "checkmark").font(.app(20, .bold)).transition(.scale.combined(with: .opacity))
                } else {
                    Text("Save").font(.app(17, .bold))
                    if amount > 0 {
                        Text(Fmt.money(amount))
                            .font(.app(11, .semibold))
                            .monospacedDigit()
                            .lineLimit(1)
                            .minimumScaleFactor(0.6)
                            .contentTransition(.numericText())
                    }
                }
            }
            .padding(.horizontal, 4)
            .frame(maxWidth: .infinity, minHeight: 30, maxHeight: height)
            .foregroundStyle(isEnabled || justSaved ? Theme.onAccent : Theme.faint)
            .background(RoundedRectangle(cornerRadius: 20).fill(isEnabled || justSaved ? Theme.accent : Theme.well))
            .animation(.snappy(duration: 0.2), value: justSaved)
            .animation(.snappy(duration: 0.2), value: amount)
        }
        .buttonStyle(PressableStyle(scale: 0.95))
        .accessibilityLabel(justSaved ? "Saved" : amount > 0 ? "Save \(Fmt.money(amount))" : "Save")
        .accessibilityInputLabels(["Save"])
    }
}
