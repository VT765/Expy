import SwiftUI

/// Shown instead of Me | Others when "Lent money" is the category: who you
/// lent it to (required), and a reminder that it isn't spending.
struct LentToField: View {
    @Binding var personId: String?

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(spacing: 8) {
                Image(systemName: "arrow.up.forward.circle")
                    .font(.app(14, .semibold))
                    .foregroundStyle(Theme.sub)
                    .accessibilityHidden(true)
                PersonMenu(personId: $personId, lending: true)
                    .font(.app(15, .semibold))
                    .tint(personId == nil ? Theme.highlight : Theme.ink)
                Spacer(minLength: 0)
            }
            .padding(.horizontal, 12)
            .frame(minHeight: 44)
            .background(RoundedRectangle(cornerRadius: 12, style: .continuous).fill(Theme.card))
            .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous)
                .strokeBorder(personId == nil ? Theme.highlight : Theme.well, lineWidth: 1))
            Text(personId == nil ? "Pick who you lent it to." : "Not counted as spending. Adds to what they owe you.")
                .font(.app(12))
                .foregroundStyle(Theme.sub)
                .padding(.leading, 4)
                .contentTransition(.opacity)
        }
        .animation(.snappy(duration: 0.2), value: personId)
    }
}
