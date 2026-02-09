import Foundation

actor CurrencyService {
    static let shared = CurrencyService()

    private let baseURL = "https://api.frankfurter.app"
    private var cache: [String: CachedRate] = [:]
    private let cacheDuration: TimeInterval = 3600 // 1 hour

    private struct CachedRate {
        let rate: Double
        let timestamp: Date

        var isValid: Bool {
            Date().timeIntervalSince(timestamp) < 3600
        }
    }

    func convert(amount: Double, from: String, to: String) async -> CalculationResult? {
        guard let rate = await getRate(from: from, to: to) else { return nil }
        return CalculationResult(value: amount * rate, displaySuffix: to)
    }

    /// Returns the exchange rate (1 unit of `from` in `to`), using cache or API.
    func getRate(from: String, to: String) async -> Double? {
        if from == to { return 1.0 }

        let cacheKey = "\(from)_\(to)"
        if let cached = cache[cacheKey], cached.isValid {
            return cached.rate
        }

        guard let url = URL(string: "\(baseURL)/latest?from=\(from)&to=\(to)") else {
            return nil
        }

        do {
            let (data, _) = try await URLSession.shared.data(from: url)
            let response = try JSONDecoder().decode(FrankfurterResponse.self, from: data)

            guard let rate = response.rates[to] else { return nil }

            cache[cacheKey] = CachedRate(rate: rate, timestamp: Date())
            return rate
        } catch {
            // Fall back to cached rate even if expired
            return cache[cacheKey]?.rate
        }
    }
}

private struct FrankfurterResponse: Codable {
    let base: String
    let date: String
    let rates: [String: Double]
}
