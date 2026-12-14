import Foundation

/// What Analytics lists for companies, people and spending on others,
/// worked out from entries. Unit-tested.
enum MoneyLines {
    /// One company: everything spent for it, what it paid back, what it owes.
    struct Company: Identifiable, Equatable {
        let id: String
        let name: String
        let spent: Double
        let paidBack: Double
        let owed: Double
    }

    /// One person you're not square with: positive owes you, negative you owe.
    struct Owed: Identifiable, Equatable {
        let id: String
        let name: String
        let owed: Double
    }

    /// Spent on one person (nil id: others in general) in a period.
    struct Spent: Identifiable, Equatable {
        let id: String
        let name: String
        let total: Double
    }

    /// Every company, biggest debt first, all time.
    static func companies(_ entries: [Entry], people: [Person], companyIds: Set<String>) -> [Company] {
        let owed = PeopleLedger.owedPaise(entries)
        var spent: [String: Int] = [:], back: [String: Int] = [:]
        for e in entries where e.deletedAt == nil {
            guard let id = e.personId, companyIds.contains(id) else { continue }
            if e.isForOthers { spent[id, default: 0] += e.amountPaise }
            else if e.kind == .credit && e.settlement { back[id, default: 0] += e.amountPaise }
        }
        return people.filter { $0.deletedAt == nil && companyIds.contains($0.id) }
            .map { Company(id: $0.id, name: $0.name, spent: Money.rupees(spent[$0.id] ?? 0),
                           paidBack: Money.rupees(back[$0.id] ?? 0), owed: Money.rupees(owed[$0.id] ?? 0)) }
            .sorted { ($0.owed, $1.name) > ($1.owed, $0.name) }
    }

    /// People (not companies) who owe you, most first, then those you owe.
    static func owed(_ entries: [Entry], people: [Person], companyIds: Set<String>) -> [Owed] {
        let owed = PeopleLedger.owedPaise(entries)
        return people.filter { $0.deletedAt == nil && !companyIds.contains($0.id) && abs(owed[$0.id] ?? 0) > 0 }
            .map { Owed(id: $0.id, name: $0.name, owed: Money.rupees(owed[$0.id] ?? 0)) }
            .sorted { $0.owed > $1.owed }
    }

    /// Spent on each person in `range`, most first; company shares don't count.
    static func spentOnOthers(_ entries: [Entry], range: DateRange, people: [Person], companyIds: Set<String>) -> [Spent] {
        var totals: [String: Int] = [:]
        for e in entries where e.deletedAt == nil && e.isForOthers && range.contains(e.date) {
            if let id = e.personId, companyIds.contains(id) { continue }
            totals[e.personId ?? "", default: 0] += e.amountPaise
        }
        let names = Dictionary(people.map { ($0.id, $0.name) }, uniquingKeysWith: { a, _ in a })
        return totals.map { Spent(id: $0.key, name: $0.key.isEmpty ? "Others" : names[$0.key] ?? "Others", total: Money.rupees($0.value)) }
            .sorted { ($0.total, $1.name) > ($1.total, $0.name) }
    }
}
