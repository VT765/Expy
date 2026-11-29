import SwiftUI

/// Calls `settled` once a paging scroll has come to rest. iOS 18+ reports
/// the scroll phase; on iOS 17 the page change itself is the signal.
struct ScrollSettled: ViewModifier {
    let page: PageSlot?
    let settled: () -> Void

    func body(content: Content) -> some View {
        if #available(iOS 18.0, *) {
            content.onScrollPhaseChange { _, phase in
                if phase == .idle { settled() }
            }
        } else {
            content.onChange(of: page) { _, _ in settled() }
        }
    }
}
