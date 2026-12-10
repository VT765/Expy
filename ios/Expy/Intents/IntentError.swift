import Foundation

enum IntentError: Error, CustomLocalizedStringResourceConvertible {
    case invalidAmount
    case noPeople
    case badSplit(String)

    var localizedStringResource: LocalizedStringResource {
        switch self {
        case .invalidAmount: "Enter an amount greater than 0."
        case .noPeople: "Add someone in Expy's People first."
        case .badSplit(let reason): "\(reason)"
        }
    }
}
