import SwiftUI

/// "To log · 3 from bank messages" with an action on the right.
struct NotificationSectionTitle<Trailing: View>: View {
    let title: String
    let detail: String?
    @ViewBuilder var trailing: Trailing

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 8) {
            Text(title).font(.app(19, .bold)).accessibilityAddTraits(.isHeader)
            if let detail {
                Text(detail).font(.app(13)).foregroundStyle(Theme.sub)
            }
            Spacer()
            trailing
        }
    }
}
