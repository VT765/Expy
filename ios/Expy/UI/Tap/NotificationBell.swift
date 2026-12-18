import SwiftUI

/// Bell in Home's top corner. The badge counts bank messages waiting to be
/// logged plus app notifications not seen yet.
struct NotificationBell: View {
    let count: Int
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: count > 0 ? "bell.badge" : "bell")
                .symbolRenderingMode(.hierarchical)
                .font(.app(18, .semibold))
                .foregroundStyle(Theme.ink)
                .frame(width: 44, height: 44)
                .background(Circle().fill(Theme.card))
                .overlay(alignment: .topTrailing) {
                    if count > 0 {
                        Text(count > 9 ? "9+" : "\(count)")
                            .font(.app(11, .bold)).monospacedDigit()
                            .foregroundStyle(.white)
                            .padding(.horizontal, 5)
                            .frame(minWidth: 18, minHeight: 18)
                            .background(Capsule().fill(Theme.danger))
                            .overlay(Capsule().strokeBorder(Theme.canvas, lineWidth: 2))
                            .offset(x: 4, y: -2)
                            .transition(.scale.combined(with: .opacity))
                    }
                }
                .contentShape(.circle)
        }
        .buttonStyle(PressableStyle())
        .animation(.snappy, value: count)
        .accessibilityLabel("Notifications")
        .accessibilityValue(count > 0 ? "\(count) new" : "None new")
    }
}
