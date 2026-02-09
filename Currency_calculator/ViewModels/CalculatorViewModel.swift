import Foundation
import Combine

@MainActor
class CalculatorViewModel: ObservableObject {
    @Published var inputText: String = ""
    @Published var result: CalculationResult?
    @Published var copied: Bool = false

    private let parser = InputParser()
    private let evaluator = ExpressionEvaluator()
    private let unitService = UnitConversionService()
    private var cancellables = Set<AnyCancellable>()
    private var currentTask: Task<Void, Never>?

    init() {
        $inputText
            .debounce(for: .milliseconds(150), scheduler: DispatchQueue.main)
            .removeDuplicates()
            .sink { [weak self] text in
                self?.evaluate(text)
            }
            .store(in: &cancellables)
    }

    func reset() {
        inputText = ""
        result = nil
        copied = false
    }

    func copyResult() {
        guard let result else { return }
        ClipboardService.copy(result.copyString)
        copied = true

        // Reset copied indicator after a brief moment
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) { [weak self] in
            self?.copied = false
        }
    }

    private func evaluate(_ input: String) {
        let trimmed = input.trimmingCharacters(in: .whitespaces)
        guard !trimmed.isEmpty else {
            result = nil
            return
        }

        let parsed = parser.parse(trimmed)

        switch parsed {
        case .math(let expression):
            if let value = evaluator.evaluate(expression) {
                result = CalculationResult(value: value, displaySuffix: nil)
            } else {
                result = nil
            }

        case .unitConversion(let value, let fromUnit, let toUnit):
            result = unitService.convert(value, from: fromUnit, to: toUnit)

        case .currencyConversion(let amount, let from, let to):
            currentTask?.cancel()
            currentTask = Task {
                let conversionResult = await CurrencyService.shared.convert(amount: amount, from: from, to: to)
                if !Task.isCancelled {
                    self.result = conversionResult
                }
            }

        case .mixed(let template, let conversions):
            currentTask?.cancel()
            currentTask = Task {
                let resolved = await self.resolveConversions(conversions)
                if Task.isCancelled { return }

                guard let values = resolved else {
                    self.result = nil
                    return
                }

                // Substitute resolved values into template
                var expression = template
                for (i, value) in values.enumerated() {
                    expression = expression.replacingOccurrences(of: "{\(i)}", with: String(value))
                }

                // Evaluate the resulting math expression
                if let value = self.evaluator.evaluate(expression) {
                    self.result = CalculationResult(value: value, displaySuffix: nil)
                } else {
                    self.result = nil
                }
            }
        }
    }

    /// Resolves all conversion placeholders to their numeric values.
    /// Returns nil if any conversion fails.
    private func resolveConversions(_ conversions: [ConversionPlaceholder]) async -> [Double]? {
        var values: [Double] = []
        for conversion in conversions {
            switch conversion {
            case .currency(let amount, let from, let to):
                guard let rate = await CurrencyService.shared.getRate(from: from, to: to) else {
                    return nil
                }
                values.append(amount * rate)
            case .unit(let value, let from, let to):
                guard let converted = unitService.convert(value, from: from, to: to) else {
                    return nil
                }
                values.append(converted.value)
            }
        }
        return values
    }
}
