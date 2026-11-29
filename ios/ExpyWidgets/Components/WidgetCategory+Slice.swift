import SwiftUI
import WidgetKit

extension WidgetCategory {
    private static let glassOpacities = [0.95, 0.7, 0.5, 0.34, 0.2]

    /// A pie slice's colour: the category's own ("Other" muted) in full colour;
    /// under tinted or clear Home Screens, which flatten colour, a step of opacity.
    func sliceColor(index: Int, mode: WidgetRenderingMode) -> Color {
        if mode != .fullColor { return Color.primary.opacity(Self.glassOpacities[min(index, Self.glassOpacities.count - 1)]) }
        return id == WidgetSnapshot.otherSliceId ? Theme.chartMuted : Theme.category(colorHex)
    }
}
