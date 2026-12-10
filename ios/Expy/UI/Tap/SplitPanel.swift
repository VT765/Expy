import SwiftData
import SwiftUI

/// Home's Others panel, shown under Me | Others:
///
///     Who?  ✓Vansh  Rahil  Father  + Add
///     [ All theirs | Split equally | Custom ]
///     Me ₹124 · Vansh ₹123 · Rahil ₹123
///
/// Tap people to add them (none picked means others in general). All
/// theirs gives them the whole amount; Split equally includes me; Custom
/// shows each share as a chip that the calculator pad types into, so the
/// system keyboard never covers the pad.
struct SplitPanel: View {
    @Bindable var model: TapModel
    @Query(filter: #Predicate<Person> { $0.deletedAt == nil }, sort: \Person.order) private var people: [Person]
    @State private var adding = false
    @State private var newName = ""

    private var picked: [String?] { model.splitPeople }
    private var shareValues: [Double?] {
        (0..<picked.count).map { i in model.shareText(i).isEmpty ? nil : AmountInput.value(model.shareText(i)) }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            ScrollView(.horizontal) {
                HStack(spacing: 6) {
                    Text("Who?").font(.app(13, .medium)).foregroundStyle(Theme.sub).accessibilityHidden(true)
                    ForEach(people) { p in
                        SplitPersonChip(name: p.name, picked: model.isInSplit(p.id)) { model.toggleSplitPerson(p.id) }
                    }
                    Button("Add", systemImage: "plus", action: startAdding)
                        .font(.app(14, .medium))
                        .padding(.horizontal, 12)
                        .frame(minHeight: 36)
                        .overlay(Capsule().strokeBorder(Theme.well, style: StrokeStyle(lineWidth: 1, dash: [4, 3])))
                        .frame(minHeight: 44)
                        .contentShape(.rect)
                        .buttonStyle(.plain)
                        .foregroundStyle(Theme.sub)
                        .accessibilityLabel("Add person")
                }
                .padding(.horizontal, Theme.gutter)
            }
            .scrollIndicators(.hidden)
            .accessibilityLabel("Who was it for")

            Picker("Split", selection: Binding(get: { model.splitMode }, set: model.setSplitMode)) {
                ForEach(SplitMode.allCases) { Text($0.title).tag($0) }
            }
            .pickerStyle(.segmented)
            .padding(.horizontal, Theme.gutter)

            Group {
                if model.splitMode == .custom {
                    ScrollView(.horizontal) {
                        HStack(spacing: 6) {
                            ForEach(shareRows, id: \.index) { row in
                                SplitShareChip(name: row.name, text: row.text, editing: model.padTarget == row.index) {
                                    model.editShare(row.index)
                                }
                            }
                            Text("Me \(Fmt.money(mine))").font(.app(13, .medium)).foregroundStyle(Theme.sub).monospacedDigit()
                        }
                        .padding(.horizontal, Theme.gutter)
                    }
                    .scrollIndicators(.hidden)
                } else {
                    Text(summary)
                        .font(.app(13, .medium))
                        .foregroundStyle(Theme.sub)
                        .monospacedDigit()
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                        .frame(minHeight: 44, alignment: .leading)
                        .padding(.horizontal, Theme.gutter)
                }
            }
            if let error = model.othersAmountError, model.value > 0 {
                Text(error)
                    .font(.app(12, .semibold))
                    .foregroundStyle(Theme.danger)
                    .padding(.horizontal, Theme.gutter)
                    .accessibilityLabel("Error: \(error)")
            }
        }
        .animation(.snappy(duration: 0.2), value: model.splitMode)
        .alert("Add person", isPresented: $adding) {
            TextField("Name", text: $newName).textInputAutocapitalization(.words)
            Button("Cancel", role: .cancel) {}
            Button("Add", action: add)
        } message: {
            Text("Someone you pay for or split with.")
        }
    }

    /// Each share's chip, built in one pass so no row reads past the end
    /// of a split that has just shrunk (say, reset after saving).
    private var shareRows: [(index: Int, name: String, text: String)] {
        picked.enumerated().map { (index: $0.offset, name: name($0.element), text: model.shareText($0.offset)) }
    }

    private func name(_ id: String?) -> String { id.flatMap { id in people.first { $0.id == id }?.name } ?? "Others" }

    private var mine: Double { OthersSplit.split(total: model.value, shares: shareValues).mine }

    /// "Me ₹124 · Vansh ₹123 · Rahil ₹123", or who gets all of it.
    private var summary: String {
        guard model.value > 0 else {
            return model.splitMode == .equal ? "Everyone pays the same, you included" : "All of it is for them"
        }
        let parts = OthersSplit.split(total: model.value, shares: shareValues)
        let theirs = zip(picked, parts.shares).map { "\(name($0)) \(Fmt.money($1))" }
        let me = parts.mine > 0 ? ["Me \(Fmt.money(parts.mine))"] : []
        return (me + theirs).joined(separator: " · ")
    }

    private func startAdding() {
        newName = ""
        adding = true
    }

    private func add() {
        let n = newName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !n.isEmpty else { return }
        model.toggleSplitPerson(DataStore.shared.addPerson(name: n).id)
    }
}
