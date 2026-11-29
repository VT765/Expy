/// SF Symbols offered for category icons (searchable by words in the name).
enum SymbolCatalog {
    static let names = [
        "fork.knife", "cup.and.saucer.fill", "mug.fill", "takeoutbag.and.cup.and.straw.fill", "birthday.cake.fill", "carrot.fill",
        "fish.fill", "popcorn.fill", "wineglass.fill", "cart.fill", "basket.fill", "bag.fill", "giftcard.fill", "gift.fill",
        "tshirt.fill", "shoe.fill", "eyeglasses", "car.fill", "bus.fill", "tram.fill", "bicycle", "scooter", "fuelpump.fill",
        "airplane", "ferry.fill", "suitcase.fill", "map.fill", "globe", "bed.double.fill", "house.fill", "building.2.fill",
        "bolt.fill", "drop.fill", "flame.fill", "wifi", "phone.fill", "iphone", "laptopcomputer", "desktopcomputer", "tv.fill",
        "gamecontroller.fill", "film.fill", "ticket.fill", "music.note", "headphones", "camera.fill", "paintbrush.fill",
        "book.fill", "graduationcap.fill", "pencil", "backpack.fill", "briefcase.fill", "creditcard.fill", "banknote.fill",
        "indianrupeesign.circle.fill", "building.columns.fill", "chart.line.uptrend.xyaxis", "percent", "doc.text.fill",
        "heart.fill", "cross.case.fill", "pills.fill", "stethoscope", "bandage.fill", "figure.walk", "figure.run", "dumbbell.fill",
        "scissors", "comb.fill", "sparkles", "star.fill", "sun.max.fill", "moon.fill", "leaf.fill", "tree.fill", "pawprint.fill",
        "dog.fill", "cat.fill", "person.fill", "person.2.fill", "figure.2.and.child.holdinghands", "hands.sparkles.fill",
        "party.popper.fill", "balloon.fill", "hammer.fill", "wrench.and.screwdriver.fill", "shippingbox.fill", "printer.fill",
        "lock.fill", "key.fill", "tag.fill", "cloud.fill", "umbrella.fill", "washer.fill", "trash.fill", "questionmark.circle.fill",
    ]

    static func search(_ query: String) -> [String] {
        let q = query.trimmingCharacters(in: .whitespaces).lowercased()
        guard !q.isEmpty else { return names }
        return names.filter { $0.replacing(".", with: " ").contains(q) }
    }
}
