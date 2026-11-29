import SwiftUI

/// "12 entries will…" summary shown before converting.
struct ConversionPreview: View {
    let category: ExpenseCategory
    let replacementName: String
    let count: Int

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label("\(count) \(count == 1 ? "entry" : "entries") will change", systemImage: "arrow.triangle.branch")
                .font(.tBodySemibold)
            Text("Marked “Others”, moved to \(replacementName), and the note gets “\(CategoryConverter.note("Recharge", adding: category.name))”. Then \(category.name) is removed. You can undo this.")
                .font(.tFootnote).foregroundStyle(Theme.sub)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: 14).fill(Theme.raised))
    }
}
