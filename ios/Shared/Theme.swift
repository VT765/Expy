import SwiftUI

/// The app's colour tokens. Each one adapts to the system appearance:
/// dark is the original near-black and ivory palette; light is blue, black
/// and white (white surfaces, near-black text, a blue accent). Change a
/// colour here and every screen follows. Contrast (WCAG 2.1) is noted per
/// token for light mode on `card`; dark values are unchanged.
enum Theme {
    // MARK: Surfaces

    /// Screen background.
    static let canvas = Color(light: "#ECF0F6", dark: "#0F0F10")
    /// Cards, sheets, the tab bar.
    static let card = Color(light: "#FFFFFF", dark: "#18181B")
    /// Controls on a card: pills, chips, round buttons, inputs.
    static let raised = Color(light: "#E1E7F0", dark: "#232326")
    /// Hairlines, grid lines, disabled fills.
    static let well = Color(light: "#D5DCE7", dark: "#2F2F33")

    // MARK: Text

    /// Primary text and icons. Light: 18.7:1.
    static let ink = Color(light: "#0B1220", dark: "#F3F1EC")
    /// Secondary text. Light: 7.7:1.
    static let sub = Color(light: "#475467", dark: "#9C9AA1")
    /// Placeholders, section labels, unselected chips. Light: 6.1:1 (4.9:1 on `raised`).
    static let faint = Color(light: "#566275", dark: "#6B6970")

    // MARK: Accent

    /// Selected pills, primary buttons. Light: blue (white text 5.6:1).
    static let accent = Color(light: "#1F5FDB", dark: "#E9E4DA")
    /// Text and icons on `accent`.
    static let onAccent = Color(light: "#FFFFFF", dark: "#151413")
    /// Emphasised marks: the highlighted bar, progress fills, control tint.
    /// Blue in light mode; ivory (same as `ink`) in dark mode.
    static let highlight = Color(light: "#1F5FDB", dark: "#F3F1EC")

    // MARK: Status

    /// Over budget, spending up. Light: 5.8:1.
    static let danger = Color(light: "#C4261D", dark: "#FF453A")
    /// Spending down, credits. Light: 5.5:1.
    static let positive = Color(light: "#17793A", dark: "#5FD38D")
    /// Getting close to a budget (80% and up). Light: 5.4:1; dark: 10.1:1.
    static let warning = Color(light: "#9A5B00", dark: "#FFB547")

    // MARK: Charts and depth

    /// De-emphasised chart marks beside a `highlight` bar (3.4:1 on the card in both modes).
    static let chartMuted = Color(light: "#7F8BA0", dark: "#6E6C73")
    /// Contrasting colour for hairline borders and press overlays; always used
    /// at low opacity (white on dark, near-black on light).
    static let edge = Color(light: "#0B1220", dark: "#FFFFFF")
    /// Drop shadows. Lighter in light mode, so cards lift without looking dirty.
    static let shadow = Color(light: "#0B1220", lightAlpha: 0.45, dark: "#000000")
    /// Dims what's behind a floating card.
    static let scrim = Color(light: "#0B1220", lightAlpha: 0.55, dark: "#000000")

    // MARK: Splash (matches the app icon)

    /// Splash and launch-screen background: the icon's blue, or its near-black in dark mode.
    static let splashBackground = Color(light: "#1F5FDB", dark: "#0B0F18")
    /// The "E" and the wordmark on the splash (white on both; 5.6:1 on the blue).
    static let splashMark = Color(light: "#FFFFFF", dark: "#FFFFFF")
    /// The underline under the "E": black on blue, blue on black, like the icon.
    static let splashLine = Color(light: "#0B1220", dark: "#1F5FDB")

    // MARK: Metrics

    static let gutter: CGFloat = 20
    static let cardRadius: CGFloat = 20

    /// A category's colour for text and thin marks: as picked in dark mode,
    /// darkened in light mode so it reads on white (every default colour
    /// reaches at least 5.2:1).
    static func category(_ hex: String) -> Color {
        Color(light: Color.darkened(hex, by: 0.5), dark: hex)
    }
}
