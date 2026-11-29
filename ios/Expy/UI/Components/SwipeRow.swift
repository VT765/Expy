import SwiftUI

/// A transaction row you can swipe: right reveals Edit, left reveals Delete,
/// and letting go past halfway runs it. Built as a small horizontal paging
/// scroll view, so iOS gives it the swipe before the page strip around it
/// (the innermost horizontal scroll wins, like the chip rows) and vertical
/// list scrolling is unaffected.
struct SwipeRow<Content: View>: View {
    let edit: () -> Void
    let delete: () -> Void
    @ViewBuilder var content: Content
    @State private var slot: RowSlot? = .content

    var body: some View {
        ScrollView(.horizontal) {
            HStack(spacing: 0) {
                SwipeRowAction(title: "Edit", icon: "pencil", tint: Theme.raised, alignment: .leading)
                    .containerRelativeFrame(.horizontal)
                    .id(RowSlot.edit)
                content
                    .containerRelativeFrame(.horizontal)
                    .id(RowSlot.content)
                SwipeRowAction(title: "Delete", icon: "trash", tint: Theme.danger, alignment: .trailing)
                    .containerRelativeFrame(.horizontal)
                    .id(RowSlot.delete)
            }
            .scrollTargetLayout()
        }
        .scrollTargetBehavior(.paging)
        .scrollPosition(id: $slot)
        .defaultScrollAnchor(.center)
        .scrollIndicators(.hidden)
        .scrollBounceBehavior(.basedOnSize)
        .fixedSize(horizontal: false, vertical: true)
        .modifier(RowSwipeSettled(slot: slot, settled: settled))
        .accessibilityAction(named: "Edit", edit)
        .accessibilityAction(named: "Delete", delete)
    }

    /// Ran past halfway onto an action: run it and slide the row back.
    private func settled() {
        guard let slot, slot != .content else { return }
        Haptics.selection()
        if slot == .edit { edit() } else { delete() }
        withAnimation(.snappy) { self.slot = .content }
    }
}
