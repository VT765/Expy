import SwiftUI

/// An Edit / Delete button revealed beside a swiped row. Hidden from
/// VoiceOver: the row offers the same actions as accessibility actions.
struct SwipeRowAction: View {
    let title: String
    let icon: String
    let tint: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 6) {
                Image(systemName: icon).font(.app(18, .semibold))
                Text(title).font(.app(13, .semibold))
            }
            .foregroundStyle(Theme.ink)
            .frame(width: SwipeRevealSnap.button)
            .frame(maxHeight: .infinity)
            .background(tint)
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .accessibilityHidden(true)
    }
}
