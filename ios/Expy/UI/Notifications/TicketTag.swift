import SwiftUI

/// Small rounded tag on a bank ticket: "🍔 Food", "HDFC Savings".
struct TicketTag<Leading: View>: View {
    let text: String
    @ViewBuilder var leading: Leading

    var body: some View {
        HStack(spacing: 5) {
            leading.accessibilityHidden(true)
            Text(text).font(.app(12.5, .medium)).lineLimit(1)
        }
        .foregroundStyle(Theme.ink)
        .padding(.horizontal, 9).frame(minHeight: 26)
        .background(RoundedRectangle(cornerRadius: 8).fill(Theme.raised))
    }
}
