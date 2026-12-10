import SwiftUI

/// One person in the split panel's "Who?" row: tap to add them to the
/// split or take them out. Picked people are filled in with a tick.
struct SplitPersonChip: View {
    let name: String
    let picked: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 5) {
                if picked { Image(systemName: "checkmark").font(.app(11, .bold)).transition(.scale.combined(with: .opacity)) }
                Text(name).font(.app(14, picked ? .semibold : .medium)).lineLimit(1)
            }
            .padding(.horizontal, 14)
            .frame(minHeight: 36)
            .foregroundStyle(picked ? Theme.onAccent : Theme.ink)
            .background(Capsule().fill(picked ? Theme.accent : Theme.raised))
            .frame(minHeight: 44)
            .contentShape(.rect)
            .animation(.snappy(duration: 0.2), value: picked)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(name)
        .accessibilityAddTraits(picked ? .isSelected : [])
        .accessibilityHint(picked ? "Takes them out of the split" : "Adds them to the split")
    }
}
