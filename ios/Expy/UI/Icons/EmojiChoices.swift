import SwiftUI

/// Emoji grid plus a field to type any emoji.
struct EmojiChoices: View {
    @Binding var selection: String
    @State private var typed = ""

    private static let emojis = Array("🍔🍕🍜☕🍺🍰🥗🍱🛒🥦🍎🥛🚕🚗⛽🚌🚇🛵✈️🏨🧳🏖️🗺️🚲🛍️👕👟💄🎁💍📱💻🎧📦🪑🛋️🧾💡💧🔥📶🏠🔑🧹🧺🛠️🐶🌱💊🏥🦷🧘🏋️💇💅🧴👶🎓📚✏️🎬🎮🎵🎟️⚽🎨📺😎🎉💳🏦📈💰💸🤝❤️🙏🎗️🚬🍷👤⭐✨📌").map(String.init)

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            TextField("Type any emoji 🙂", text: $typed)
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity, minHeight: 40)
                .background(Capsule().fill(Theme.raised))
                .onChange(of: typed) { _, v in useTyped(v) }
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 4), count: 8), spacing: 4) {
                ForEach(Self.emojis, id: \.self) { e in
                    Button { pick(e) } label: {
                        Text(e).font(.app(26))
                            .frame(maxWidth: .infinity, minHeight: 44)
                            .background(RoundedRectangle(cornerRadius: 10).fill(e == selection ? Theme.well : .clear))
                    }
                    .accessibilityAddTraits(e == selection ? .isSelected : [])
                }
            }
        }
    }

    private func pick(_ e: String) {
        selection = e
        Haptics.selection()
    }

    private func useTyped(_ v: String) {
        if let first = v.first(where: { $0.unicodeScalars.contains { $0.properties.isEmojiPresentation || $0.properties.isEmoji && $0.value > 0x238C } }) {
            selection = String(first)
        }
        if !typed.isEmpty { typed = "" }
    }
}
