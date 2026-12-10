import SwiftUI

/// "Vansh ₹120" in Custom mode: tap it and the calculator pad types that
/// person's share. The one being typed has a bright outline.
struct SplitShareChip: View {
    let name: String
    let text: String
    let editing: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Text(name).font(.app(13, .medium)).foregroundStyle(Theme.sub).lineLimit(1)
                Text(text.isEmpty ? "₹0" : "₹" + AmountInput.display(text))
                    .font(.app(15, .semibold))
                    .monospacedDigit()
                    .foregroundStyle(text.isEmpty ? Theme.faint : Theme.ink)
                    .contentTransition(.numericText())
            }
            .padding(.horizontal, 12)
            .frame(minHeight: 36)
            .background(Capsule().fill(Theme.raised))
            .overlay(Capsule().strokeBorder(editing ? Theme.ink : .clear, lineWidth: 1.5))
            .frame(minHeight: 44)
            .contentShape(.rect)
            .animation(.snappy(duration: 0.15), value: text)
        }
        .buttonStyle(.plain)
        .accessibilityLabel("\(name)'s share")
        .accessibilityValue(text.isEmpty ? "None" : Fmt.money(AmountInput.value(text)))
        .accessibilityHint(editing ? "Type it on the number pad" : "Type this share on the number pad")
        .accessibilityAddTraits(editing ? .isSelected : [])
    }
}
