import SwiftUI

/// The tiny grey label at the top of a widget ("Today", "Budget"…): the
/// number under it does the talking.
struct WidgetTitle: View {
    let text: String
    var icon: String?

    var body: some View {
        Label {
            Text(text)
        } icon: {
            if let icon { Image(systemName: icon) }
        }
        .labelStyle(.titleAndIcon)
        .font(.app(12, .semibold))
        .foregroundStyle(Theme.sub)
        .lineLimit(1)
    }
}
