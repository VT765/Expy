import SwiftUI

/// A person's initial in a circle.
struct PersonAvatar: View {
    let name: String
    var size: CGFloat = 36

    var body: some View {
        Text(name.first.map { String($0).uppercased() } ?? "?")
            .font(.app(size * 0.44, .semibold))
            .foregroundStyle(Theme.ink)
            .frame(width: size, height: size)
            .background(Circle().fill(Theme.raised))
            .accessibilityHidden(true)
    }
}
