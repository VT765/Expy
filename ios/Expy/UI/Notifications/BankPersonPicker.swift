import SwiftUI

/// "Lent to" / "Borrowed from": one person, picked from avatar bubbles.
struct BankPersonPicker: View {
    let title: String
    let people: [Person]
    @Binding var selection: String?

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title).font(.app(15, .semibold)).foregroundStyle(Theme.sub)
            if people.isEmpty {
                Text("Add people in Profile › People & loans first.").font(.app(14)).foregroundStyle(Theme.sub)
            }
            ScrollView(.horizontal) {
                HStack(spacing: 14) {
                    ForEach(people) { p in
                        PersonBubble(name: p.name, selected: selection == p.id) {
                            Haptics.selection()
                            selection = p.id
                        }
                    }
                }
            }
            .scrollIndicators(.hidden)
        }
    }
}
