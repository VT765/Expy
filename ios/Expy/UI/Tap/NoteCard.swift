import SwiftUI

/// The note, in a small card that rises with the keyboard: the field,
/// the guessed category, and recent notes for this category to tap.
struct NoteCard: View {
    @Bindable var model: TapModel
    let recentNotes: [String]
    var suggestion: ExpenseCategory?
    var acceptSuggestion: () -> Void = {}
    @Environment(\.dismiss) private var dismiss
    @FocusState private var focused: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Note").font(.app(17, .semibold)).accessibilityAddTraits(.isHeader)
                Spacer()
                Button("Done", action: done).font(.app(16, .semibold)).frame(minHeight: 44)
            }
            HStack(spacing: 8) {
                TextField("Add a note", text: $model.note, prompt: Text("e.g. Dinner with Vansh").foregroundStyle(Theme.faint))
                    .focused($focused)
                    .submitLabel(.done)
                    .onSubmit(done)
                    .font(.app(16))
                    .frame(maxWidth: .infinity, minHeight: 44)
                if !model.note.isEmpty {
                    Button("Clear note", systemImage: "xmark.circle.fill", action: clear)
                        .labelStyle(.iconOnly)
                        .foregroundStyle(Theme.faint)
                        .frame(width: 32, height: 44)
                }
            }
            .padding(.leading, 14).padding(.trailing, 6)
            .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(Theme.raised))
            if let suggestion {
                SuggestedCategoryChip(category: suggestion, action: acceptSuggestion)
            } else if model.note.isEmpty && !recentNotes.isEmpty {
                ScrollView(.horizontal) {
                    HStack(spacing: 6) {
                        ForEach(recentNotes, id: \.self) { n in
                            RecentNoteChip(text: n) { model.useNote(n) }
                        }
                    }
                }
                .scrollIndicators(.hidden)
            }
            Spacer(minLength: 0)
        }
        .padding(.horizontal, Theme.gutter)
        .padding(.top, 16)
        .tint(Theme.ink)
        .presentationDetents([.height(210)])
        .presentationCornerRadius(28)
        .presentationBackground(Theme.card)
        .onAppear { focused = true }
    }

    private func clear() {
        Haptics.selection()
        model.note = ""
    }

    private func done() { dismiss() }
}
