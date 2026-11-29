import Foundation

extension WidgetSnapshot {
    /// Believable figures for the widget gallery and placeholders.
    static let sample: WidgetSnapshot = {
        var s = WidgetSnapshot()
        s.todaySpent = 840
        s.usualDailySpend = 1_040
        s.budget = WidgetBudget(total: 30_000, spent: 17_600, left: 12_400, daysLeft: 12, perDay: 1_030, status: .onTrack)
        s.pace = WidgetPace(expectedByToday: 19_700, aheadBy: -2_100, projectedTotal: 31_800)
        s.weekDays = [620, 1_150, 480, 840, 0, 0, 0]
        s.todayIndex = 3
        s.thisWeekTotal = 3_090
        s.lastWeekTotal = 5_100
        s.topCategories = [
            WidgetCategory(id: "cat_food", emoji: "🍔", name: "Food", colorHex: "#FF6B6B", amount: 5_200),
            WidgetCategory(id: "cat_groceries", emoji: "🛒", name: "Groceries", colorHex: "#5FD38D", amount: 4_100),
            WidgetCategory(id: "cat_transport", emoji: "🚕", name: "Transport", colorHex: "#FFB340", amount: 2_300),
        ]
        s.quickLog = [
            WidgetCategory(id: "cat_food", emoji: "🍔", name: "Food", colorHex: "#FF6B6B"),
            WidgetCategory(id: "cat_groceries", emoji: "🛒", name: "Groceries", colorHex: "#5FD38D"),
            WidgetCategory(id: "cat_transport", emoji: "🚕", name: "Transport", colorHex: "#FFB340"),
            WidgetCategory(id: "cat_shopping", emoji: "🛍️", name: "Shopping", colorHex: "#E8D25A"),
        ]
        s.categorySlices = s.topCategories + [
            WidgetCategory(id: "cat_shopping", emoji: "🛍️", name: "Shopping", colorHex: "#E8D25A", amount: 1_900),
            WidgetCategory(id: WidgetSnapshot.otherSliceId, emoji: "✨", name: "Other", colorHex: "#9DB0C4", amount: 4_100),
        ]
        s.accounts = [
            WidgetAccount(id: "acc_cash", name: "Cash", isCash: true, balance: 2_450),
            WidgetAccount(id: "acc_hdfc", name: "HDFC", isCash: false, balance: 48_200),
            WidgetAccount(id: "acc_sbi", name: "SBI", isCash: false, balance: 12_750),
        ]
        s.generatedAt = .now
        return s
    }()
}
