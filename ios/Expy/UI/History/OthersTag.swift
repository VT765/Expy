import SwiftUI

/// Small grey tag on History rows spent for someone else: their name, or
/// "Others" when it isn't anyone in particular.
struct OthersTag: View {
    var name: String?

    var body: some View {
        Text(name ?? "Others")
            .lineLimit(1)
            .font(.app(10, .semibold))
            .foregroundStyle(Theme.sub)
            .padding(.horizontal, 6).padding(.vertical, 2)
            .background(Capsule().fill(Theme.raised))
            .accessibilityHidden(true)
    }
}
