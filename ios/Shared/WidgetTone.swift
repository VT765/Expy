import SwiftUI

/// Each widget's identity colour: it tints the widget's background so the
/// widgets tell apart at a glance on the Home Screen. The tint stays light
/// enough that `Theme.ink` and `Theme.sub` keep their contrast on top of it.
enum WidgetTone {
    case blue, green, amber, violet, teal

    var color: Color {
        switch self {
        case .blue: Color(light: "#1F5FDB", dark: "#4C8DFF")
        case .green: Theme.positive
        case .amber: Theme.warning
        case .violet: Color(light: "#6B46E5", dark: "#A08BFF")
        case .teal: Color(light: "#0E7C86", dark: "#3CC8D2")
        }
    }
}
