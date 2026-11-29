import SwiftUI

/// Half-open drawer: one full-width widget at a time, swiped sideways like a
/// Smart Stack, with page dots under it. Being the innermost horizontal
/// scroll, it takes sideways swipes before the app's page swipe does.
struct InsightsCarousel: View {
    let snapshot: InsightsSnapshot
    let categories: [String: ExpenseCategory]
    let namespace: Namespace.ID
    @Binding var page: InsightsPage?
    /// Taller with larger text.
    @ScaledMetric(relativeTo: .body) private var pageHeight = 196.0

    var body: some View {
        VStack(spacing: 6) {
            ScrollView(.horizontal) {
                LazyHStack(spacing: 10) {
                    ForEach(InsightsPage.allCases, id: \.self) { p in
                        InsightsPageView(page: p, snapshot: snapshot, categories: categories, namespace: namespace)
                            .containerRelativeFrame(.horizontal)
                            .frame(height: pageHeight)
                            .id(p)
                    }
                }
                .scrollTargetLayout()
            }
            .scrollTargetBehavior(.viewAligned)
            .scrollPosition(id: $page)
            .scrollIndicators(.hidden)
            .scrollClipDisabled()
            PageDots(pages: InsightsPage.allCases, current: $page)
        }
    }
}
