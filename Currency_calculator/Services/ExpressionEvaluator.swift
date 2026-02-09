import Foundation
import Expression

private func deg2rad(_ degrees: Double) -> Double {
    degrees * .pi / 180.0
}

private func rad2deg(_ radians: Double) -> Double {
    radians * 180.0 / .pi
}

struct ExpressionEvaluator {
    func evaluate(_ input: String) -> Double? {
        // Normalize input: replace common symbols
        var normalized = input
        normalized = normalized.replacingOccurrences(of: "\u{00D7}", with: "*") // ×
        normalized = normalized.replacingOccurrences(of: "\u{00F7}", with: "/") // ÷
        normalized = normalized.replacingOccurrences(of: "\u{221A}", with: "sqrt") // √

        let expression = AnyExpression(
            normalized,
            constants: [
                "pi": Double.pi,
                "e": M_E,
            ],
            symbols: [
                .function("sin", arity: 1): { args in
                    sin(deg2rad(args[0] as! Double))
                },
                .function("cos", arity: 1): { args in
                    cos(deg2rad(args[0] as! Double))
                },
                .function("tan", arity: 1): { args in
                    tan(deg2rad(args[0] as! Double))
                },
                .function("asin", arity: 1): { args in
                    rad2deg(asin(args[0] as! Double))
                },
                .function("acos", arity: 1): { args in
                    rad2deg(acos(args[0] as! Double))
                },
                .function("atan", arity: 1): { args in
                    rad2deg(atan(args[0] as! Double))
                },
                .function("sqrt", arity: 1): { args in
                    sqrt(args[0] as! Double)
                },
                .function("log", arity: 1): { args in
                    log10(args[0] as! Double)
                },
                .function("ln", arity: 1): { args in
                    log(args[0] as! Double)
                },
                .function("abs", arity: 1): { args in
                    abs(args[0] as! Double)
                },
                .infix("^"): { args in
                    pow(args[0] as! Double, args[1] as! Double)
                },
            ]
        )

        return try? expression.evaluate()
    }
}
