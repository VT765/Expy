import SwiftUI
import WidgetKit

extension View {
    /// The widget's background: the card colour washed with its tone towards
    /// the bottom corner. Removed by the system under tinted or clear Home Screens.
    func widgetSurface(_ tone: WidgetTone) -> some View {
        containerBackground(for: .widget) {
            ZStack {
                Theme.card
                LinearGradient(colors: [tone.color.opacity(0.04), tone.color.opacity(0.24)],
                               startPoint: .topLeading, endPoint: .bottomTrailing)
            }
        }
    }
}
