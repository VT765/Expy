import SwiftUI

/// "Who" field on the edit card: the person a share is for, as a menu in a
/// rounded field (like the account field).
struct PersonMenuField: View {
    @Binding var personId: String?

    var body: some View {
        TitledGroup(title: "Who") {
            HStack(spacing: 10) {
                Image(systemName: "person.2").font(.app(15, .medium)).foregroundStyle(Theme.sub).accessibilityHidden(true)
                PersonMenu(personId: $personId).font(.tBody).tint(Theme.ink)
                Spacer(minLength: 0)
            }
            .padding(.horizontal, 16).frame(minHeight: 48)
            .background(RoundedRectangle(cornerRadius: 14).fill(Theme.raised))
        }
    }
}
