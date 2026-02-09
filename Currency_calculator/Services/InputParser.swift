import Foundation

struct InputParser {
    // Non-anchored: find conversions anywhere in the expression
    private static let currencyInlinePattern = #"(\d+\.?\d*)\s*([A-Za-z]{3})\s+(?:in|to)\s+([A-Za-z]{3})"#
    private static let unitInlinePattern = #"(\d+\.?\d*)\s*([A-Za-z]+)\s+(?:in|to)\s+([A-Za-z]+)"#

    static let validCurrencies: Set<String> = [
        "USD", "EUR", "GBP", "JPY", "AUD", "CAD", "CHF", "CNY", "SEK", "NZD",
        "MXN", "SGD", "HKD", "NOK", "KRW", "TRY", "RUB", "INR", "BRL", "ZAR",
        "DKK", "PLN", "TWD", "THB", "IDR", "HUF", "CZK", "ILS", "CLP", "PHP",
        "AED", "COP", "SAR", "MYR", "RON", "BGN", "HRK", "ISK"
    ]

    func parse(_ input: String) -> InputType {
        let trimmed = input.trimmingCharacters(in: .whitespaces)
        let (conversions, template) = extractConversions(trimmed)

        if conversions.isEmpty {
            return .math(expression: trimmed)
        }

        // Check if the entire input is just a single conversion (no surrounding math)
        let mathOnly = template
            .replacingOccurrences(of: #"\{0\}"#, with: "", options: .regularExpression)
            .trimmingCharacters(in: .whitespaces)

        if conversions.count == 1 && mathOnly.isEmpty {
            switch conversions[0] {
            case .currency(let amount, let from, let to):
                return .currencyConversion(amount: amount, fromCurrency: from, toCurrency: to)
            case .unit(let value, let from, let to):
                return .unitConversion(value: value, fromUnit: from, toUnit: to)
            }
        }

        return .mixed(template: template, conversions: conversions)
    }

    /// Scans the input left-to-right, finds validated conversion sub-expressions,
    /// replaces them with `{0}`, `{1}`, etc., and returns the placeholder list + template.
    private func extractConversions(_ input: String) -> ([ConversionPlaceholder], String) {
        var conversions: [ConversionPlaceholder] = []
        var result = ""
        var remaining = Substring(input)
        let unitService = UnitConversionService()

        let currencyRegex = try! NSRegularExpression(pattern: Self.currencyInlinePattern, options: .caseInsensitive)
        let unitRegex = try! NSRegularExpression(pattern: Self.unitInlinePattern, options: .caseInsensitive)

        while !remaining.isEmpty {
            let str = String(remaining)
            let nsRange = NSRange(str.startIndex..., in: str)

            // Find earliest valid currency or unit match
            let cm = currencyRegex.firstMatch(in: str, range: nsRange)
            let um = unitRegex.firstMatch(in: str, range: nsRange)

            let bestMatch = pickBestMatch(currency: cm, unit: um, in: str, unitService: unitService)

            guard let (match, isCurrency) = bestMatch else {
                result += str
                break
            }

            let fullRange = Range(match.range, in: str)!

            // Append text before the match
            result += str[str.startIndex..<fullRange.lowerBound]

            // Add placeholder
            let idx = conversions.count
            result += "{\(idx)}"

            let amountRange = Range(match.range(at: 1), in: str)!
            let fromRange = Range(match.range(at: 2), in: str)!
            let toRange = Range(match.range(at: 3), in: str)!
            let amount = Double(str[amountRange])!

            if isCurrency {
                conversions.append(.currency(
                    amount: amount,
                    from: String(str[fromRange]).uppercased(),
                    to: String(str[toRange]).uppercased()
                ))
            } else {
                conversions.append(.unit(
                    value: amount,
                    from: String(str[fromRange]).lowercased(),
                    to: String(str[toRange]).lowercased()
                ))
            }

            remaining = str[fullRange.upperBound...]
        }

        return (conversions, result)
    }

    /// Given optional currency and unit regex matches, pick the earliest valid one.
    private func pickBestMatch(
        currency cm: NSTextCheckingResult?,
        unit um: NSTextCheckingResult?,
        in str: String,
        unitService: UnitConversionService
    ) -> (NSTextCheckingResult, Bool)? {
        let validCurrency = cm.flatMap { isValidCurrency($0, in: str) ? $0 : nil }
        let validUnit = um.flatMap { isValidUnit($0, in: str, service: unitService) ? $0 : nil }

        switch (validCurrency, validUnit) {
        case let (c?, u?):
            // Pick whichever starts earlier; prefer currency on tie (more specific)
            return c.range.location <= u.range.location ? (c, true) : (u, false)
        case let (c?, nil):
            return (c, true)
        case let (nil, u?):
            return (u, false)
        case (nil, nil):
            return nil
        }
    }

    private func isValidCurrency(_ match: NSTextCheckingResult, in str: String) -> Bool {
        guard match.numberOfRanges == 4,
              let fromRange = Range(match.range(at: 2), in: str),
              let toRange = Range(match.range(at: 3), in: str) else { return false }
        let from = String(str[fromRange]).uppercased()
        let to = String(str[toRange]).uppercased()
        return Self.validCurrencies.contains(from) && Self.validCurrencies.contains(to)
    }

    private func isValidUnit(_ match: NSTextCheckingResult, in str: String, service: UnitConversionService) -> Bool {
        guard match.numberOfRanges == 4,
              let fromRange = Range(match.range(at: 2), in: str),
              let toRange = Range(match.range(at: 3), in: str) else { return false }
        let from = String(str[fromRange]).lowercased()
        let to = String(str[toRange]).lowercased()
        return service.canConvert(from: from, to: to)
    }
}
