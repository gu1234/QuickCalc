import Foundation

enum InputType {
    case math(expression: String)
    case unitConversion(value: Double, fromUnit: String, toUnit: String)
    case currencyConversion(amount: Double, fromCurrency: String, toCurrency: String)
    /// A mixed expression containing conversion sub-expressions embedded in math.
    /// The `template` has placeholders like `{0}`, `{1}` for each conversion.
    case mixed(template: String, conversions: [ConversionPlaceholder])
}

enum ConversionPlaceholder {
    case currency(amount: Double, from: String, to: String)
    case unit(value: Double, from: String, to: String)
}
