import Observation
import SwiftUI

/// Opens the entry cards from anywhere (History rows, Home's recent list):
/// a tap shows details, a swipe right edits. The cards float over the whole
/// app, tab bar included, with the background blurred.
@MainActor
@Observable
final class EntryCardPresenter {
    var card: EntryCard?

    func show(_ e: Entry) { card = .detail(e) }
    func edit(_ e: Entry) { card = .edit(e) }
    func close() { card = nil }
}

extension EnvironmentValues {
    @Entry var entryCards: EntryCardPresenter?
}
