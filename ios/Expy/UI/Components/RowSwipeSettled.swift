import SwiftUI

/// Calls `settled` once a swipe row stops moving (iOS 18+ scroll phase; on
/// iOS 17 the slot change is the signal).
struct RowSwipeSettled: ViewModifier {
    let slot: RowSlot?
    let settled: () -> Void

    func body(content: Content) -> some View {
        if #available(iOS 18.0, *) {
            content.onScrollPhaseChange { _, phase in if phase == .idle { settled() } }
        } else {
            content.onChange(of: slot) { _, _ in settled() }
        }
    }
}
