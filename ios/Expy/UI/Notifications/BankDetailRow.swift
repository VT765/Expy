import SwiftUI

/// Icon, title and a control on the right, in the details card.
struct BankDetailRow<Control: View>: View {
    let symbol: String
    let title: String
    @ViewBuilder var control: Control

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: symbol)
                .font(.app(14, .semibold)).foregroundStyle(Theme.sub)
                .frame(width: 28, height: 28)
                .background(RoundedRectangle(cornerRadius: 8).fill(Theme.raised))
                .accessibilityHidden(true)
            Text(title).font(.app(15))
            Spacer(minLength: 12)
            control
        }
        .padding(.horizontal, 12)
        .frame(minHeight: 54)
    }
}
