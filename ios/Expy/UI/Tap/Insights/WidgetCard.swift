import SwiftUI

/// A widget-style card: a tiny grey label with an icon in the card's tone,
/// then content, on a rounded tile washed with that tone towards the bottom
/// corner, so each card reads as its own little app at a glance.
struct WidgetCard<Content: View>: View {
    let title: String
    let icon: String
    var tone: WidgetTone = .blue
    @ViewBuilder var content: Content

    private static var radius: CGFloat { 22 }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label {
                Text(title).foregroundStyle(Theme.sub)
            } icon: {
                Image(systemName: icon).foregroundStyle(tone.color)
            }
            .font(.app(12, .semibold))
            .lineLimit(1)
            content
        }
        .padding(14)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background {
            RoundedRectangle(cornerRadius: Self.radius, style: .continuous)
                .fill(Theme.raised.opacity(0.85))
                .overlay {
                    RoundedRectangle(cornerRadius: Self.radius, style: .continuous)
                        .fill(LinearGradient(colors: [tone.color.opacity(0.03), tone.color.opacity(0.2)],
                                             startPoint: .topLeading, endPoint: .bottomTrailing))
                }
        }
        .overlay(RoundedRectangle(cornerRadius: Self.radius, style: .continuous).strokeBorder(Theme.edge.opacity(0.06), lineWidth: 1))
        // Shadow on an unclipped wrapper, so it isn't cut off.
        .compositingGroup()
        .shadow(color: Theme.shadow.opacity(0.25), radius: 10, y: 4)
        .accessibilityElement(children: .combine)
    }
}
