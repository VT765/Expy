import SwiftUI
import WidgetKit

/// One Quick log button: the category's emoji (full colour only; Liquid
/// Glass would flatten it into a white blob) above its name.
struct QuickLogTile: View {
    let category: WidgetCategory
    @Environment(\.widgetRenderingMode) private var mode

    var body: some View {
        VStack(spacing: 4) {
            if mode == .fullColor {
                Text(category.emoji).font(.system(size: 24))
            }
            Text(category.name)
                .font(.app(mode == .fullColor ? 12 : 14, .semibold))
                .foregroundStyle(Theme.ink)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
        }
        .padding(.horizontal, 4)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background {
            ContainerRelativeShape()
                .fill(mode == .fullColor ? Theme.card.opacity(0.72) : Color.primary.opacity(0.15))
        }
    }
}
