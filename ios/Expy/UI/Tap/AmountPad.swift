import SwiftUI

/// The in-app number pad for the amount (1–9, ".", 0, delete; hold delete
/// to clear), with the same keys as the PIN pad. Same input rules as before:
/// at most 9 rupee digits and 2 paise digits.
struct AmountPad: View {
    @Bindable var model: TapModel
    let keyHeight: Double

    var body: some View {
        // Keys give up height (down to 30 pt) when an extra row needs the room.
        NumPad(showsDecimal: true, keyHeight: keyHeight, minKeyHeight: 30) { key in
            model.amount = AmountInput.press(model.amount, key)
        } onBackspace: {
            if !model.amount.isEmpty { model.amount.removeLast() }
        } onClear: {
            model.amount = ""
        }
        .accessibilityElement(children: .contain)
        .accessibilityLabel("Number pad")
    }
}
