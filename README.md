# QuickCalc

A lightweight macOS menu bar calculator that accepts free-text input. Type math expressions, unit conversions, or currency conversions and get results in real-time as you type.

Activate it from anywhere with **Option + Space**.

## Features

### Math Expressions
Standard arithmetic with support for advanced functions:

| Input | Result |
|---|---|
| `(2 + 3) * 4` | 20 |
| `2^10` | 1024 |
| `sin(90)` | 1 |
| `sqrt(144)` | 12 |
| `log(1000)` | 3 |
| `pi * 2` | 6.2831853072 |

**Supported operators:** `+` `-` `*` `/` `^` (power) `()` (grouping)

**Supported functions:** `sin` `cos` `tan` `asin` `acos` `atan` `sqrt` `log` (base 10) `ln` (natural) `abs`

**Constants:** `pi` `e`

Trigonometric functions use degrees (not radians).

### Unit Conversions
Type `<value> <unit> in <unit>` or `<value> <unit> to <unit>`:

| Input | Result |
|---|---|
| `5 km in miles` | 3.10686 miles |
| `100 celsius to fahrenheit` | 212 fahrenheit |
| `10 lb in kg` | 4.53592 kg |
| `1 gallon to liters` | 3.78541 liters |

**Supported categories:** length, temperature, mass, volume, speed, area, duration.

### Currency Conversions
Live exchange rates via the [Frankfurter API](https://frankfurter.dev) (no API key required):

| Input | Result |
|---|---|
| `100 USD in EUR` | (live rate) EUR |
| `50 GBP to JPY` | (live rate) JPY |

Rates are cached for 1 hour. Supports 38 currencies including USD, EUR, GBP, JPY, ILS, CAD, AUD, CHF, and more.

### Mixed Expressions
Combine conversions with math in a single expression:

| Input | Result |
|---|---|
| `5 ILS in USD * 10` | Converts, then multiplies by 10 |
| `100 USD in EUR + 50` | Converts, then adds 50 |
| `5 km in miles * 2` | Converts, then doubles |

## Keyboard Shortcuts

| Shortcut | Action |
|---|---|
| **Option + Space** | Show / hide the calculator (global, works from any app) |
| **Enter** | Copy result to clipboard and close |
| **Escape** | Close without copying |
| Click the result | Copy to clipboard (panel stays open) |

The copied value is the raw number only (e.g. `3.10686`, not `3.10686 miles`).

## Requirements

- macOS 13.0+
- Xcode 15+ (for building)

## Building & Running

### From the command line

```bash
# If your default swift points to Command Line Tools, set Xcode's toolchain:
export DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer

swift build
.build/debug/Currency_calculator
```

### From Xcode

1. Open `Package.swift` in Xcode
2. Select the `Currency_calculator` scheme
3. Press **Cmd + R**

The app appears as an **f(x)** icon in the menu bar. Click it for options, or press **Option + Space** to open the calculator panel.

## Architecture

```
Currency_calculator/
├── App/
│   ├── Currency_calculatorApp.swift      # Entry point
│   └── AppDelegate.swift                 # Menu bar, hotkey, panel lifecycle
├── Views/
│   └── CalculatorPanelView.swift         # Floating panel UI
├── ViewModels/
│   └── CalculatorViewModel.swift         # Input debouncing, parse → evaluate → display
├── Services/
│   ├── InputParser.swift                 # Detects input type (math / unit / currency / mixed)
│   ├── ExpressionEvaluator.swift         # Math evaluation via Expression library
│   ├── UnitConversionService.swift       # Apple Measurement API wrapper
│   ├── CurrencyService.swift             # Frankfurter API client with 1-hour cache
│   └── ClipboardService.swift            # NSPasteboard wrapper
├── Infrastructure/
│   └── FloatingPanel.swift               # NSPanel setup (floating, vibrancy, animations)
└── Models/
    ├── InputType.swift                   # Parse result types
    └── CalculationResult.swift           # Display + copy formatting
```

### Dependencies

- [Expression](https://github.com/nicklockwood/Expression) — math expression parsing
- [KeyboardShortcuts](https://github.com/sindresorhus/KeyboardShortcuts) — global hotkey registration

### How it works

1. User types in the floating panel
2. Input is debounced (150ms) then passed to `InputParser`
3. The parser scans for conversion sub-expressions (currency/unit) via regex
4. Conversions are resolved to numbers and substituted back into the expression
5. The full expression is evaluated as math by the `Expression` library
6. The result is displayed in real-time

## License

MIT
