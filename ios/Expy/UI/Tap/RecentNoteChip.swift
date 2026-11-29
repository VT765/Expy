import SwiftUI

/// Small chip that fills the note with a recently used one.
struct RecentNoteChip: View {
    let text: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 4) {
                Image(systemName: "clock.arrow.circlepath").font(.app(10, .semibold)).accessibilityHidden(true)
                Text(text).font(.app(12, .medium)).lineLimit(1)
            }
            .padding(.horizontal, 10).frame(height: 28)
            .foregroundStyle(Theme.sub)
            .background(Capsule().fill(Theme.raised))
            .contentShape(.capsule)
        }
        .buttonStyle(PressableStyle())
        .accessibilityLabel("Use note \(text)")
    }
}
