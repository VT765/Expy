import SwiftUI

/// A transaction row you can swipe: right reveals an Edit button, left a
/// Delete button. A swipe only ever reveals a button; nothing runs until you
/// tap it, so a long or fast swipe (say, one meant to change tab) can't edit
/// or delete by mistake. Tapping the row while a button shows slides it back.
/// Built as a small horizontal scroll view, so iOS gives it the swipe before
/// the page strip around it, and vertical list scrolling is unaffected.
struct SwipeRow<Content: View>: View {
    let edit: () -> Void
    let delete: () -> Void
    @ViewBuilder var content: Content
    @State private var isOpen = false

    var body: some View {
        ScrollViewReader { proxy in
        ScrollView(.horizontal) {
            HStack(spacing: 0) {
                SwipeRowAction(title: "Edit", icon: "pencil", tint: Theme.raised) { run(edit, proxy) }
                content
                    .containerRelativeFrame(.horizontal)
                    .id(Self.contentId)
                    .overlay {
                        if isOpen { Color.clear.contentShape(.rect).onTapGesture { close(proxy) } }
                    }
                SwipeRowAction(title: "Delete", icon: "trash", tint: Theme.danger) { run(delete, proxy) }
            }
        }
        .scrollTargetBehavior(SwipeRevealSnap())
        .defaultScrollAnchor(.center)
        .scrollIndicators(.hidden)
        .fixedSize(horizontal: false, vertical: true)
        .modifier(SwipeOpenWatcher(isOpen: $isOpen))
        }
        .accessibilityAction(named: "Edit", edit)
        .accessibilityAction(named: "Delete", delete)
    }

    private static var contentId: String { "content" }

    private func close(_ proxy: ScrollViewProxy) {
        withAnimation(.snappy) { proxy.scrollTo(Self.contentId, anchor: .center) }
    }

    private func run(_ action: () -> Void, _ proxy: ScrollViewProxy) {
        close(proxy)
        action()
    }
}
