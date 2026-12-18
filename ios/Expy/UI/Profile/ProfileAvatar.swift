import SwiftUI

/// Your initial on a soft blue–violet circle.
struct ProfileAvatar: View {
    let name: String
    var size: CGFloat = 36

    var body: some View {
        Text(name.trimmingCharacters(in: .whitespaces).first.map { String($0).uppercased() } ?? "Me")
            .font(.app(size * (name.isEmpty ? 0.34 : 0.42), .bold))
            .foregroundStyle(Color(hex: "#151413"))
            .frame(width: size, height: size)
            .background(Circle().fill(LinearGradient(colors: [Color(hex: "#7FB0FF"), Color(hex: "#B49CFF")],
                                                     startPoint: .topLeading, endPoint: .bottomTrailing)))
            .accessibilityHidden(true)
    }
}
