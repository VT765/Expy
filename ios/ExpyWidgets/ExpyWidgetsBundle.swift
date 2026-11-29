import SwiftUI
import WidgetKit

/// Every Expy widget. They all read the snapshot the app writes to the App Group.
@main
struct ExpyWidgetsBundle: WidgetBundle {
    var body: some Widget {
        SummaryWidget()
        TodayWidget()
        BudgetWidget()
        PaceWidget()
        WeekWidget()
        QuickLogWidget()
        OverviewWidget()
        LockBudgetWidget()
        LockTodayWidget()
        LockInlineWidget()
        LogExpenseControl()
    }
}
