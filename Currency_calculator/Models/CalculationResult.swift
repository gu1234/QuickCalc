import Foundation

struct CalculationResult {
    let value: Double
    let displaySuffix: String?

    var displayString: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.maximumFractionDigits = 10
        formatter.minimumFractionDigits = 0
        // Remove trailing zeros
        formatter.usesGroupingSeparator = false

        let formatted = formatter.string(from: NSNumber(value: value)) ?? "\(value)"
        if let suffix = displaySuffix {
            return "\(formatted) \(suffix)"
        }
        return formatted
    }

    var copyString: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.maximumFractionDigits = 10
        formatter.minimumFractionDigits = 0
        formatter.usesGroupingSeparator = false
        return formatter.string(from: NSNumber(value: value)) ?? "\(value)"
    }
}
