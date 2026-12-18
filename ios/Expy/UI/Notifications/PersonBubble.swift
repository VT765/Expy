import SwiftUI

/// A person as an initial in a circle with their name under it; a tick
/// badge when picked.
struct PersonBubble: View {
    let name: String
    let selected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 6) {
                Text(String(name.prefix(1)).uppercased())
                    .font(.app(19, .bold))
                    .frame(width: 52, height: 52)
                    .foregroundStyle(selected ? Theme.onAccent : Theme.ink)
                    .background(Circle().fill(selected ? Theme.accent : Theme.card))
                    .overlay(alignment: .bottomTrailing) {
                        if selected {
                            Image(systemName: "checkmark.circle.fill")
                                .font(.app(17))
                                .foregroundStyle(Theme.positive, Theme.canvas)
                                .offset(x: 3, y: 3)
                                .transition(.scale)
                        }
                    }
                Text(name).font(.app(12, .medium)).lineLimit(1).frame(maxWidth: 64)
                    .foregroundStyle(selected ? Theme.ink : Theme.sub)
            }
        }
        .buttonStyle(PressableStyle())
        .accessibilityLabel(name)
        .accessibilityAddTraits(selected ? .isSelected : [])
    }
}
