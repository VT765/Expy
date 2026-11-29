import SwiftUI

/// A category picker shown as a menu in a rounded field.
struct CategoryMenuField: View {
    let title: String
    @Binding var selection: String?
    let options: [ExpenseCategory]

    var body: some View {
        Picker(title, selection: $selection) {
            if selection == nil { Text("Choose…").tag(String?.none) }
            ForEach(options) { c in Text("\(c.emoji) \(c.name)").tag(Optional(c.id)) }
        }
        .pickerStyle(.menu)
        .tint(Theme.ink)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 8).frame(minHeight: 48)
        .background(RoundedRectangle(cornerRadius: 14).fill(Theme.raised))
    }
}
