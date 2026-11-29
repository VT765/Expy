import SwiftUI
import UIKit

extension Color {
    init(hex: String) {
        let (r, g, b) = Self.components(hex)
        self.init(.sRGB, red: r, green: g, blue: b, opacity: 1)
    }

    /// A colour that follows the system appearance (and updates live when it changes).
    init(light: String, lightAlpha: Double = 1, dark: String, darkAlpha: Double = 1) {
        let l = Self.uiColor(light, alpha: lightAlpha)
        let d = Self.uiColor(dark, alpha: darkAlpha)
        self.init(uiColor: UIColor { $0.userInterfaceStyle == .dark ? d : l })
    }

    /// Category tint used behind emoji and on selected chips.
    func tint(_ opacity: Double = 0.16) -> Color { self.opacity(opacity) }

    /// `hex` with each channel scaled by `factor` (0…1), as a hex string.
    static func darkened(_ hex: String, by factor: Double) -> String {
        let (r, g, b) = components(hex)
        func byte(_ v: Double) -> String { String(format: "%02X", Int((v * factor * 255).rounded(.down))) }
        return "#" + byte(r) + byte(g) + byte(b)
    }

    private static func components(_ hex: String) -> (Double, Double, Double) {
        let s = hex.trimmingCharacters(in: CharacterSet(charactersIn: "#"))
        let v = UInt64(s, radix: 16) ?? 0x9DB0C4
        return (Double((v >> 16) & 0xFF) / 255, Double((v >> 8) & 0xFF) / 255, Double(v & 0xFF) / 255)
    }

    private static func uiColor(_ hex: String, alpha: Double) -> UIColor {
        let (r, g, b) = components(hex)
        return UIColor(red: r, green: g, blue: b, alpha: alpha)
    }
}
