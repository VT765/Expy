import SwiftUI

/// "+ Add note" as a small dashed capsule; once there's a note, the note
/// itself in a solid capsule. Either opens the note card.
struct NoteButton: View {
    let note: String
    let action: () -> Void

    private var isEmpty: Bool { note.isEmpty }

    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Image(systemName: isEmpty ? "plus" : "note.text").font(.app(13, .semibold))
                Text(isEmpty ? "Add note" : note).font(.app(14, .medium)).lineLimit(1)
            }
            .padding(.horizontal, 14)
            .frame(minHeight: 44)
            .foregroundStyle(isEmpty ? Theme.sub : Theme.ink)
            .background(Capsule().fill(isEmpty ? Color.clear : Theme.card))
            .overlay {
                Capsule().strokeBorder(Theme.well, style: StrokeStyle(lineWidth: 1, dash: isEmpty ? [4, 3] : []))
            }
            .contentShape(.capsule)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(isEmpty ? "Add note" : "Note: \(note)")
        .accessibilityHint(isEmpty ? "" : "Edit the note")
    }
}
