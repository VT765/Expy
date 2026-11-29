import SwiftUI

/// The Edit / Delete panel revealed behind a swiped row; its label sits at
/// the edge the row slides away from.
struct SwipeRowAction: View {
    let title: String
    let icon: String
    let tint: Color
    let alignment: HorizontalAlignment

    var body: some View {
        Label(title, systemImage: icon)
            .font(.app(14, .semibold))
            .foregroundStyle(Theme.ink)
            .padding(.horizontal, 24)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: alignment == .leading ? .trailing : .leading)
            .background(tint)
            .accessibilityHidden(true)
    }
}
