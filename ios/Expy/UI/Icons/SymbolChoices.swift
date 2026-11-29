import SwiftUI

/// Searchable grid of SF Symbols for a category icon.
struct SymbolChoices: View {
    @Binding var selection: String?
    let colorHex: String
    @State private var query = ""

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            TextField("Search symbols (car, food, gift…)", text: $query)
                .autocorrectionDisabled()
                .textInputAutocapitalization(.never)
                .fieldStyle()
            let results = SymbolCatalog.search(query)
            if results.isEmpty {
                Text("No symbols match “\(query)”.").font(.tFootnote).foregroundStyle(Theme.sub)
            }
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 4), count: 6), spacing: 4) {
                ForEach(results, id: \.self) { name in
                    Button { pick(name) } label: {
                        Image(systemName: name)
                            .font(.app(20, .semibold))
                            .foregroundStyle(name == selection ? Theme.category(colorHex) : Theme.ink)
                            .frame(maxWidth: .infinity, minHeight: 48)
                            .background(RoundedRectangle(cornerRadius: 10).fill(name == selection ? Theme.well : .clear))
                    }
                    .accessibilityLabel(name.replacing(".", with: " "))
                    .accessibilityAddTraits(name == selection ? .isSelected : [])
                }
            }
        }
    }

    private func pick(_ name: String) {
        selection = name
        Haptics.selection()
    }
}
