import SwiftUI

/// One numpad key: a digit/"." label or an SF Symbol.
struct NumPadKey: View {
    var label: String?
    var systemImage: String?
    var accessibilityName: String?
    let height: Double
    /// Lets the key shrink down to this height when space is short (nil = fixed).
    var minHeight: Double?
    /// The key's colour: operator keys on the calculator pad use a darker well.
    var fill = Theme.raised
    let action: () -> Void

    var body: some View {
        Button(action: press) {
            ZStack {
                if let systemImage {
                    Image(systemName: systemImage).font(.app(22, .medium))
                } else {
                    Text(label ?? "").font(.app(25, .medium))
                }
            }
            .frame(maxWidth: .infinity, minHeight: minHeight ?? height, maxHeight: minHeight == nil ? nil : height)
            .foregroundStyle(Theme.ink)
            .background(RoundedRectangle(cornerRadius: 20).fill(fill))
        }
        .buttonStyle(NumPadKeyStyle())
        .accessibilityLabel(accessibilityName ?? label ?? "")
    }

    private func press() {
        Haptics.tap()
        action()
    }
}
