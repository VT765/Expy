import SwiftUI

/// Swipe left/right on a tab's page to move to the neighbouring tab, while
/// keeping the system tab bar. Each page sits in a horizontal paging scroll
/// view between two empty neighbours, so iOS handles the gesture: the page
/// follows the finger with native physics, and any button under the finger
/// is cancelled as soon as the swipe starts (a simultaneous drag gesture
/// couldn't do that, so buttons fired at the end of a swipe). When the
/// scroll settles on a neighbour, the tab changes and the new page glides in.
/// Nested scrolling (chip rows, lists) keeps working as usual. Turned off in
/// Settings ("Swipe between tabs"), it leaves the page untouched.
struct PageSwipe: ViewModifier {
    let tab: AppTab
    @AppStorage("swipeBetweenTabs") private var enabled = true
    @Environment(\.appRouter) private var router
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var page: PageSlot? = .current
    @State private var slideX = 0.0
    @State private var fade = 1.0
    @State private var width = 390.0

    /// How far the incoming page starts from its resting place, as a fraction of the width.
    private static let entry = 0.25

    private var previous: AppTab? { router?.neighbour(of: tab, by: -1) }
    private var next: AppTab? { router?.neighbour(of: tab, by: 1) }

    func body(content: Content) -> some View {
        if enabled { swipeable(content) } else { content }
    }

    private func swipeable(_ content: Content) -> some View {
        GeometryReader { geo in
            ScrollView(.horizontal) {
                HStack(spacing: 0) {
                    if previous != nil { Color.clear.frame(width: geo.size.width).id(PageSlot.previous) }
                    content
                        .frame(width: geo.size.width, height: geo.size.height)
                        .offset(x: slideX)
                        .opacity(fade)
                        .id(PageSlot.current)
                    if next != nil { Color.clear.frame(width: geo.size.width).id(PageSlot.next) }
                }
                .scrollTargetLayout()
            }
            .scrollTargetBehavior(.paging)
            // Open on the page itself, not the empty neighbour slot.
            .defaultScrollAnchor(previous == nil ? .leading : next == nil ? .trailing : .center)
            .scrollPosition(id: $page)
            .scrollIndicators(.hidden)
            .modifier(ScrollSettled(page: page, settled: settled))
        }
        .onGeometryChange(for: Double.self, of: { $0.size.width }, action: { width = $0 })
        .onChange(of: router?.tab) { _, new in if new == tab { slideIn() } }
    }

    /// The swipe finished on a neighbour: switch tab, and quietly re-centre this page for next time.
    private func settled() {
        guard let router, let slot = page, slot != .current else { return }
        let target = slot == .previous ? previous : next
        if let target { router.tab = target }
        var t = Transaction()
        t.disablesAnimations = true
        withTransaction(t) { page = .current }
    }

    private func slideIn() {
        guard !reduceMotion, let router else { return }
        var t = Transaction()
        t.disablesAnimations = true
        withTransaction(t) {
            slideX = Double(router.direction) * width * Self.entry
            fade = 0
        }
        withAnimation(.spring(response: 0.34, dampingFraction: 0.9)) {
            slideX = 0
            fade = 1
        }
    }
}

extension View {
    /// Makes this tab's page swipeable to its neighbours.
    func pageSwipe(_ tab: AppTab) -> some View { modifier(PageSwipe(tab: tab)) }
}
