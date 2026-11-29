import SwiftData
import SwiftUI

/// Settings → Categories → Convert to Others: pick an old person category and
/// a replacement, see what will change, apply. The last one can be undone.
struct ConvertToOthersView: View {
    @Query(filter: #Predicate<ExpenseCategory> { $0.deletedAt == nil }, sort: \ExpenseCategory.order)
    private var categories: [ExpenseCategory]
    @Environment(\.dismiss) private var dismiss
    @State private var sourceId: String?
    @State private var replacementId = Defaults.otherCategoryId

    private var debitCategories: [ExpenseCategory] { categories.filter { !$0.isCredit } }
    private var source: ExpenseCategory? { debitCategories.first { $0.id == sourceId } }
    private var replacement: ExpenseCategory? { debitCategories.first { $0.id == replacementId } }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 22) {
                    Text("For categories that were really a person, like Brother, Friend or Parents. Their entries become “Others” and keep the name in the note.")
                        .font(.tFootnote).foregroundStyle(Theme.sub)
                    TitledGroup(title: "Category to convert") {
                        CategoryMenuField(title: "Category to convert", selection: $sourceId,
                                          options: debitCategories.filter { !Defaults.isFallback($0.id) })
                    }
                    TitledGroup(title: "Move its entries to") {
                        CategoryMenuField(title: "Move its entries to", selection: Binding($replacementId),
                                          options: debitCategories.filter { $0.id != sourceId })
                    }
                    if let source {
                        ConversionPreview(category: source, replacementName: replacement?.name ?? "Other",
                                          count: DataStore.shared.conversionCount(source))
                    }
                }
                .padding(Theme.gutter)
            }
            .safeAreaInset(edge: .bottom) {
                PrimaryButton(title: "Convert", action: convert)
                    .disabled(source == nil || sourceId == replacementId)
                    .padding(.horizontal, Theme.gutter).padding(.bottom, 8)
            }
            .navigationTitle("Convert to Others")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .cancellationAction) { Button("Cancel", action: cancel).tint(Theme.sub) } }
        }
        .presentationBackground(Theme.card)
    }

    private func cancel() { dismiss() }

    private func convert() {
        guard let source else { return }
        let c = DataStore.shared.convertToOthers(source, replacementId: replacementId)
        Haptics.success()
        // Undo lives in Categories ("Undo last conversion"), which stays in sync with it.
        ToastCenter.shared.show("Converted \(c.entries.count) \(c.entries.count == 1 ? "entry" : "entries") to Others")
        dismiss()
    }
}
