import SwiftUI

/// A capsule with a small chevron that opens a menu ("Today ▾"), 44 pt tall to tap.
struct DetailPill: View {
    let title: String
    var systemImage: String?

    var body: some View {
        HStack(spacing: 5) {
            if let systemImage { Image(systemName: systemImage).font(.app(12, .semibold)) }
            Text(title).font(.app(14, .medium)).lineLimit(1)
            Image(systemName: "chevron.down").font(.app(10, .bold)).foregroundStyle(Theme.sub)
        }
        .padding(.horizontal, 14)
        .frame(minHeight: 44)
        .foregroundStyle(Theme.ink)
        .background(Capsule().fill(Theme.card))
        .overlay { Capsule().strokeBorder(Theme.well) }
        .contentShape(.capsule)
        .fixedSize()
    }
}
