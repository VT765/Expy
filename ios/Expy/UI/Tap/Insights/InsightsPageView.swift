import SwiftUI

/// One carousel page. Each card carries a matched-geometry id, so opening the
/// drawer fully moves it to its place in the full layout instead of popping.
struct InsightsPageView: View {
    let page: InsightsPage
    let snapshot: InsightsSnapshot
    let categories: [String: ExpenseCategory]
    let namespace: Namespace.ID

    var body: some View {
        switch page {
        case .today:
            TodayCard(snapshot: snapshot, categories: categories)
                .matchedGeometryEffect(id: InsightsPage.today, in: namespace)
        case .week:
            WeekCard(snapshot: snapshot)
                .matchedGeometryEffect(id: InsightsPage.week, in: namespace)
        case .budget:
            BudgetWidget(snapshot: snapshot)
                .matchedGeometryEffect(id: InsightsPage.budget, in: namespace)
        case .pace:
            PaceRow(snapshot: snapshot)
                .matchedGeometryEffect(id: InsightsPage.pace, in: namespace)
        }
    }
}
