import SwiftUI

/// "Split with": tap people to share the cost equally with them (you
/// included). Shows what each person pays and what's left for you.
struct BankSplitPicker: View {
    let people: [Person]
    @Binding var selected: [String]
    let total: Double

    private var each: Double { OthersSplit.equalShare(total: total, people: selected.count) }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .firstTextBaseline) {
                Text("Split with").font(.app(15, .semibold)).foregroundStyle(Theme.sub)
                Spacer()
                if !selected.isEmpty {
                    Text("\(Fmt.money(each)) each · you \(Fmt.money(total - each * Double(selected.count)))")
                        .font(.app(13, .semibold)).monospacedDigit().foregroundStyle(Theme.highlight)
                } else {
                    Text("Just me").font(.app(13)).foregroundStyle(Theme.faint)
                }
            }
            ScrollView(.horizontal) {
                HStack(spacing: 14) {
                    ForEach(people) { p in
                        PersonBubble(name: p.name, selected: selected.contains(p.id)) { toggle(p.id) }
                    }
                }
            }
            .scrollIndicators(.hidden)
        }
        .animation(.snappy(duration: 0.2), value: selected)
    }

    private func toggle(_ id: String) {
        Haptics.selection()
        if let i = selected.firstIndex(of: id) { selected.remove(at: i) } else { selected.append(id) }
    }
}
