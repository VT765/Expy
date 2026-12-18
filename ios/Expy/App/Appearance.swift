import SwiftUI

/// System, Light or Dark, chosen in Profile or Settings.
enum Appearance: String, CaseIterable, Hashable {
    case system, light, dark

    static let key = "appearance"

    var title: String {
        switch self {
        case .system: "System"
        case .light: "Light"
        case .dark: "Dark"
        }
    }

    var scheme: ColorScheme? {
        switch self {
        case .system: nil
        case .light: .light
        case .dark: .dark
        }
    }
}
