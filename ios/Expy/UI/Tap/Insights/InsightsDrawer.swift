import SwiftUI

/// Home's swipe-up insights drawer, modelled on the Smart Stack: a frosted
/// panel that rests in the free space above Save showing today's total, and
/// snaps (following the swipe's speed) to half open (Today + last 7 days) or
/// fully open (budget, pace and categories too). Swipe down, tap the grabber
/// or tap outside to collapse. Collapsed, it only covers empty space. When
/// there's no room for the peek, it only shows once opened from "Today: ₹X"
/// (`openRequest`), and goes away again when collapsed.
struct InsightsDrawer: View {
    let snapshot: InsightsSnapshot
    let categories: [String: ExpenseCategory]
    /// Empty space under the form; the peek fills it.
    let freeSpace: CGFloat
    /// Bumped to open the drawer fully from outside.
    var openRequest = 0

    @State private var detent = DrawerDetent.peek
    /// Live drag, in points upwards.
    @State private var drag: CGFloat = 0
    @State private var dragging = false
    /// Height of the half-open carousel (cards + dots), measured.
    @State private var firstRow: CGFloat = 222
    @State private var page: InsightsPage? = .today
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private static let radius: CGFloat = 30

    var body: some View {
        GeometryReader { geo in
            let m = DrawerMetrics(container: geo.size.height, freeSpace: freeSpace, firstRow: firstRow)
            if m.isAvailable || detent != .peek || dragging {
                drawer(m)
                    .transition(.opacity)
            }
        }
        .animation(.easeOut(duration: 0.2), value: freeSpace > DrawerMetrics.minPeek + DrawerMetrics.peekGap)
        .onChange(of: freeSpace) { old, space in
            // The keyboard just took the room: put the drawer away. (Not when
            // there was never room, or it couldn't stay open after "Today".)
            let room = DrawerMetrics.minPeek + DrawerMetrics.peekGap
            if old >= room, space < room, detent != .peek { detent = .peek }
        }
        .onChange(of: openRequest) { _, _ in snap(to: .full) }
        .onDisappear { detent = .peek; drag = 0 }
        #if DEBUG
        .onAppear {
            if let d = Demo.value("-demoDrawer") { detent = d == "full" ? .full : d == "half" ? .half : .peek }
        }
        #endif
    }

    // MARK: Layout

    private func drawer(_ m: DrawerMetrics) -> some View {
        let h = height(m)
        let opening = m.opening(h)
        let expanding = m.expanding(h)
        return ZStack(alignment: .bottom) {
            if opening > 0.001 {
                Button("Close insights", action: collapse)
                    .buttonStyle(BlurredBackdropStyle())
                    .opacity(opening)
                    .accessibilityHidden(true) // the escape gesture and grabber close it for VoiceOver
            }
            panel(m, height: h, opening: opening, expanding: expanding)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
    }

    private func panel(_ m: DrawerMetrics, height h: CGFloat, opening: Double, expanding: Double) -> some View {
        VStack(spacing: 0) {
            grabber(m)
                .gesture(dragGesture(m))
            // Only there once the drawer opens, so VoiceOver doesn't find it under the peek.
            title
                .opacity(opening)
                .hidden(opening < 0.01)
                .gesture(dragGesture(m))
            ScrollViewReader { proxy in
                ScrollView {
                    InsightsCards(snapshot: snapshot, categories: categories, expanded: h > (m.half + m.full) / 2,
                                  opening: opening, expanding: expanding, page: $page, carouselHeight: { firstRow = $0 })
                        .padding(.horizontal, 12)
                        .padding(.top, 4)
                        .padding(.bottom, 16)
                        .id(ScrollTop.top)
                }
                .scrollDisabled(detent != .full || dragging)
                .scrollIndicators(.hidden)
                .onChange(of: detent) { _, d in if d != .full { proxy.scrollTo(ScrollTop.top, anchor: .top) } }
            }
            // Fully open, the cards scroll and the grabber/title drag; otherwise the whole panel drags.
            .gesture(dragGesture(m), including: detent == .full ? .subviews : .all)
            .accessibilityHidden(opening < 0.5)
        }
        .frame(height: h, alignment: .top)
        .overlay(alignment: .top) {
            peekButton(m)
                .opacity(1 - min(1, opening * 1.8))
                .allowsHitTesting(opening < 0.05)
                .accessibilityHidden(opening > 0.5)
        }
        .frame(maxWidth: .infinity)
        .background {
            RoundedRectangle(cornerRadius: Self.radius, style: .continuous)
                .fill(.ultraThinMaterial)
                .overlay(RoundedRectangle(cornerRadius: Self.radius, style: .continuous).fill(Theme.card.opacity(0.72)))
        }
        .overlay(RoundedRectangle(cornerRadius: Self.radius, style: .continuous).strokeBorder(Theme.edge.opacity(0.07), lineWidth: 1))
        .clipShape(RoundedRectangle(cornerRadius: Self.radius, style: .continuous))
        .shadow(color: Theme.shadow.opacity(0.2 + 0.25 * opening), radius: 10 + 14 * opening, y: -2)
        .padding(.horizontal, Theme.gutter - 8)
        .accessibilityElement(children: .contain)
        .accessibilityAction(.escape) { if detent != .peek { collapse() } }
    }

    private func grabber(_ m: DrawerMetrics) -> some View {
        Button(action: advance) {
            Capsule()
                .fill(Theme.faint)
                .frame(width: 36, height: 5)
                .frame(maxWidth: .infinity, minHeight: 20)
                .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Spending insights")
        .accessibilityValue(detent.name)
        .accessibilityHint(detent == .full ? "Collapses the drawer" : "Shows more")
        .accessibilityAdjustableAction { direction in
            switch direction {
            case .increment: snap(to: DrawerDetent(rawValue: detent.rawValue + 1) ?? .full)
            case .decrement: snap(to: DrawerDetent(rawValue: detent.rawValue - 1) ?? .peek)
            @unknown default: break
            }
        }
    }

    private var title: some View {
        HStack(alignment: .firstTextBaseline) {
            Text("Insights").font(.app(22, .bold)).foregroundStyle(Theme.ink)
                .accessibilityAddTraits(.isHeader)
            Spacer()
            Text(snapshot.cycleLabel).font(.app(13, .medium)).foregroundStyle(Theme.sub)
        }
        .lineLimit(1)
        .padding(.horizontal, 20)
        .frame(height: DrawerMetrics.header - 20, alignment: .center)
        .contentShape(.rect)
    }

    /// The collapsed content; tap to open halfway.
    private func peekButton(_ m: DrawerMetrics) -> some View {
        Button(action: { snap(to: .half) }) {
            InsightsPeek(snapshot: snapshot, roomy: m.peek >= 110)
                .frame(maxWidth: .infinity)
                .frame(height: m.peek - 20)
                .padding(.top, 20) // under the grabber
                .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .gesture(dragGesture(m))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(peekLabel)
        .accessibilityHint("Shows spending insights")
    }

    private var peekLabel: String {
        var s = "Spent today \(Fmt.money(snapshot.today))"
        if let daily = snapshot.dailyBudget, let status = snapshot.dailyStatus {
            s += " of \(Fmt.money(daily)) daily budget. \(status.title)"
        }
        return s
    }

    // MARK: Motion

    /// Current height: the resting detent plus the live drag, rubber-banded
    /// past the shortest and tallest detents.
    private func height(_ m: DrawerMetrics) -> CGFloat {
        let raw = m.height(detent) + drag
        if raw > m.full { return m.full + (raw - m.full) * 0.15 }
        if raw < m.peek { return m.peek - (m.peek - raw) * 0.15 }
        return raw
    }

    private func dragGesture(_ m: DrawerMetrics) -> some Gesture {
        DragGesture(minimumDistance: 6, coordinateSpace: .global)
            .onChanged { v in
                dragging = true
                drag = -v.translation.height
            }
            .onEnded { v in
                let current = height(m)
                // Where the drawer would coast to at this release speed.
                let projected = m.height(detent) - v.predictedEndTranslation.height
                let target = m.target(projected: projected)
                settle(to: target, from: current, velocity: -v.velocity.height, m)
            }
    }

    /// Springs to `target`, starting at the finger's speed.
    private func settle(to target: DrawerDetent, from current: CGFloat, velocity: CGFloat, _ m: DrawerMetrics) {
        let distance = m.height(target) - current
        let relative = abs(distance) < 1 ? 0 : min(30, max(-30, velocity / distance))
        if target != detent { Haptics.soft() }
        withAnimation(motion(initialVelocity: relative)) {
            detent = target
            drag = 0
        }
        dragging = false
    }

    private func motion(initialVelocity: Double = 0) -> Animation {
        reduceMotion ? .easeInOut(duration: 0.22)
                     : .interpolatingSpring(mass: 1, stiffness: 260, damping: 28, initialVelocity: initialVelocity)
    }

    private func snap(to d: DrawerDetent) {
        guard d != detent else { return }
        Haptics.soft()
        withAnimation(motion()) { detent = d }
    }

    private func advance() { snap(to: detent == .full ? .peek : DrawerDetent(rawValue: detent.rawValue + 1) ?? .full) }
    private func collapse() { snap(to: .peek) }
}

private enum ScrollTop: Hashable { case top }
