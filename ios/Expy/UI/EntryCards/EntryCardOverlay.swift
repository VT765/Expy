import SwiftUI

/// Blurs and dims the app behind an open entry card; tapping outside the
/// card closes it. The card scales in (fades only with Reduce Motion).
struct EntryCardOverlay: View {
    @Bindable var presenter: EntryCardPresenter
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ZStack {
            if let card = presenter.card {
                // Tap anywhere outside the card to close it.
                Button("Close", action: presenter.close)
                    .buttonStyle(BlurredBackdropStyle())
                    .ignoresSafeArea()
                    .transition(.opacity)
                Group {
                    switch card {
                    case .detail(let e):
                        EntryDetailCard(entry: e, edit: { presenter.edit(e) }, close: presenter.close)
                    case .edit(let e):
                        EditEntryCard(entry: e, close: presenter.close)
                    }
                }
                .id(card.id)
                .accessibilityAddTraits(.isModal)
                .accessibilityAction(.escape, presenter.close)
                .transition(reduceMotion ? .opacity : .scale(scale: 0.92).combined(with: .opacity))
            }
        }
        .animation(reduceMotion ? .easeOut(duration: 0.2) : .spring(response: 0.32, dampingFraction: 0.86), value: presenter.card?.id)
    }
}
