import SwiftUI

/// Home's top row: today's spending (opens Insights) on the left, the
/// notification bell on the right.
struct HomeTopBar: View {
    let openInsights: () -> Void
    @Environment(\.appRouter) private var router
    @State private var inbox = ReviewInbox.shared
    @State private var notices = NoticeLog.shared

    var body: some View {
        HStack {
            TodaySpentLine(open: openInsights)
            Spacer(minLength: 8)
            NotificationBell(count: inbox.count + notices.unread, action: open)
        }
        .padding(.horizontal, Theme.gutter - 4)
    }

    private func open() {
        Haptics.selection()
        router?.showingNotifications = true
    }
}
