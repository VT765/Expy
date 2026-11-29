import SwiftUI

extension View {
    /// Keeps the layout space but removes the view (and its accessibility
    /// element) while `hidden` is true.
    @ViewBuilder func hidden(_ hidden: Bool) -> some View {
        if hidden { self.hidden() } else { self }
    }
}
