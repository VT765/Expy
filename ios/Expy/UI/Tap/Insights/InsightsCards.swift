import SwiftUI

/// The drawer's widgets. Half open: a sideways carousel (Today, Last 7 days,
/// Budget, Pace) with page dots. Fully open: the same cards settle into one
/// scrolling layout (Budget on top, Today + 7 days, Pace, then Top
/// categories), each flying to its new place. Everything also fades and
/// scales with the drawer's height, so cards grow into place.
struct InsightsCards: View {
    let snapshot: InsightsSnapshot
    let categories: [String: ExpenseCategory]
    /// Past the midpoint between half and full.
    let expanded: Bool
    /// 0 at the peek → 1 half open.
    let opening: Double
    /// 0 half open → 1 fully open.
    let expanding: Double
    @Binding var page: InsightsPage?
    let carouselHeight: (CGFloat) -> Void
    @Namespace private var cards
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        Group {
            if expanded {
                VStack(spacing: 12) {
                    BudgetWidget(snapshot: snapshot)
                        .matchedGeometryEffect(id: InsightsPage.budget, in: cards)
                    HStack(spacing: 12) {
                        TodayCard(snapshot: snapshot, categories: categories)
                            .matchedGeometryEffect(id: InsightsPage.today, in: cards)
                        WeekCard(snapshot: snapshot)
                            .matchedGeometryEffect(id: InsightsPage.week, in: cards)
                    }
                    .fixedSize(horizontal: false, vertical: true)
                    PaceRow(snapshot: snapshot)
                        .fixedSize(horizontal: false, vertical: true)
                        .matchedGeometryEffect(id: InsightsPage.pace, in: cards)
                    CategoriesWidget(snapshot: snapshot, categories: categories)
                        .opacity(expanding)
                        .scaleEffect(reduceMotion ? 1 : 0.9 + 0.1 * expanding, anchor: .top)
                        .transition(reduceMotion ? .opacity : .scale(scale: 0.9, anchor: .top).combined(with: .opacity))
                }
            } else {
                InsightsCarousel(snapshot: snapshot, categories: categories, namespace: cards, page: $page)
                    .onGeometryChange(for: CGFloat.self, of: { $0.size.height }, action: carouselHeight)
            }
        }
        .scaleEffect(reduceMotion ? 1 : 0.92 + 0.08 * opening, anchor: .top)
        .opacity(opening)
        .animation(reduceMotion ? .easeInOut(duration: 0.2) : .spring(response: 0.45, dampingFraction: 0.86), value: expanded)
    }
}
