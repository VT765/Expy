import SwiftUI

/// Tracks whether a swipe row is showing a button (iOS 18+; on iOS 17 the row
/// still works, it just doesn't close when you tap it).
struct SwipeOpenWatcher: ViewModifier {
    @Binding var isOpen: Bool

    func body(content: Content) -> some View {
        if #available(iOS 18.0, *) {
            content.onScrollGeometryChange(for: Bool.self, of: { abs($0.contentOffset.x - SwipeRevealSnap.button) > 1 }) { _, open in
                if open && !isOpen { Haptics.selection() }
                isOpen = open
            }
        } else {
            content
        }
    }
}
