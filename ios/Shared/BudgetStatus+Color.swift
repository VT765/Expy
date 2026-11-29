import SwiftUI

extension BudgetStatus {
    var color: Color {
        switch self {
        case .onTrack: Theme.positive
        case .close: Theme.warning
        case .over: Theme.danger
        }
    }

    var icon: String {
        switch self {
        case .onTrack: "checkmark.circle.fill"
        case .close: "exclamationmark.circle.fill"
        case .over: "exclamationmark.triangle.fill"
        }
    }
}
