import SwiftUI

/// The note: an always-ready field with a note icon (tap and type, no extra
/// step), a clear button, and the guessed category beside it. Under it, while
/// the note is empty, one-tap chips with recent notes for this category.
struct NoteRow: View {
    @Bindable var model: TapModel
    let recentNotes: [String]
    var suggestion: ExpenseCategory?
    var acceptSuggestion: () -> Void = {}
    /// Owned by Tap, which hides the number pad while the note is typed.
    var focused: FocusState<Bool>.Binding

    private var isEmpty: Bool { model.note.isEmpty }

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 10) {
                Image(systemName: isEmpty ? "note.text.badge.plus" : "note.text")
                    .font(.app(16, .medium))
                    .foregroundStyle(focused.wrappedValue || !isEmpty ? Theme.ink : Theme.faint)
                    .contentTransition(.symbolEffect(.replace))
                    .accessibilityHidden(true)
                TextField("Add a note", text: $model.note, prompt: Text("Add a note").foregroundStyle(Theme.faint))
                    .focused(focused)
                    .submitLabel(.done)
                    .onSubmit(finishNote)
                    .font(.app(15))
                    .foregroundStyle(Theme.ink)
                    .frame(maxWidth: .infinity, minHeight: 44)
                if let suggestion {
                    SuggestedCategoryChip(category: suggestion, action: acceptSuggestion)
                        .transition(.opacity.combined(with: .scale(scale: 0.9)))
                }
                if !isEmpty {
                    Button("Clear note", systemImage: "xmark.circle.fill", action: clear)
                        .labelStyle(.iconOnly)
                        .font(.app(16))
                        .foregroundStyle(Theme.faint)
                        .frame(width: 32, height: 44)
                        .contentShape(.rect)
                        .transition(.opacity)
                }
            }
            .padding(.leading, 14).padding(.trailing, 6)
            .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(Theme.card))
            .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous)
                .strokeBorder(focused.wrappedValue ? Theme.sub : Theme.well, lineWidth: 1))
            .animation(.snappy(duration: 0.2), value: isEmpty)
            .animation(.snappy(duration: 0.2), value: suggestion?.id)
            .animation(.easeOut(duration: 0.15), value: focused.wrappedValue)

            ScrollView(.horizontal) {
                HStack(spacing: 6) {
                    ForEach(recentNotes, id: \.self) { n in
                        RecentNoteChip(text: n) { model.useNote(n) }
                    }
                }
                .padding(.horizontal, Theme.gutter)
            }
            .scrollIndicators(.hidden)
            .scrollClipDisabled()
            .padding(.horizontal, -Theme.gutter)
            .frame(height: 30)
            .opacity(isEmpty && !recentNotes.isEmpty ? 1 : 0)
            .allowsHitTesting(isEmpty)
            .accessibilityHidden(!isEmpty)
        }
        .padding(.horizontal, Theme.gutter)
    }

    private func clear() {
        Haptics.selection()
        model.note = ""
    }

    private func finishNote() { focused.wrappedValue = false }
}
