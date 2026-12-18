import SwiftUI

/// Nothing waiting and no activity yet.
struct NotificationsEmpty: View {
    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: "bell.slash")
                .font(.app(30, .semibold))
                .foregroundStyle(Theme.faint)
                .frame(width: 72, height: 72)
                .background(Circle().fill(Theme.raised))
                .accessibilityHidden(true)
            Text("You're all caught up").font(.app(17, .semibold))
            Text("Bank messages to log, budget alerts and recurring entries show up here.")
                .font(.app(14)).foregroundStyle(Theme.sub)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 60)
    }
}
