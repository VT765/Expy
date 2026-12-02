import SwiftUI

/// Tap's "For others" row under Me | Others (see `OthersShareField`).
struct OthersAmountField: View {
    @Bindable var model: TapModel
    var focused: FocusState<Bool>.Binding

    var body: some View {
        OthersShareField(total: model.value, text: $model.othersAmount, focused: focused, personId: $model.personId,
                         extra: $model.extraShares, extraMaxHeight: 52)
            .padding(.horizontal, Theme.gutter)
    }
}
