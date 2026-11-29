import SwiftUI

/// Small page dots under the carousel: the current page is a longer, brighter
/// capsule. Tap a dot to jump; VoiceOver swipes up/down to change page.
struct PageDots: View {
    let pages: [InsightsPage]
    @Binding var current: InsightsPage?

    var body: some View {
        HStack(spacing: 6) {
            ForEach(pages, id: \.self) { p in
                let on = p == (current ?? pages.first)
                Button { withAnimation(.snappy) { current = p } } label: {
                    Capsule()
                        .fill(on ? Theme.ink : Theme.faint.opacity(0.6))
                        .frame(width: on ? 16 : 6, height: 6)
                        .frame(height: 20)
                        .contentShape(.rect)
                }
                .buttonStyle(.plain)
            }
        }
        .animation(.snappy(duration: 0.25), value: current)
        .accessibilityElement()
        .accessibilityLabel("Insights page")
        .accessibilityValue("\(index + 1) of \(pages.count), \((current ?? pages.first)?.name ?? "")")
        .accessibilityAdjustableAction { direction in
            let next = direction == .increment ? index + 1 : index - 1
            if pages.indices.contains(next) { withAnimation(.snappy) { current = pages[next] } }
        }
    }

    private var index: Int { pages.firstIndex(of: current ?? pages.first ?? .today) ?? 0 }
}
