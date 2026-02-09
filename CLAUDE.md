# QuickCalc - macOS Menu Bar Calculator

## Project Overview

QuickCalc is a macOS menu bar calculator app built with Swift and SwiftUI. It provides a Spotlight-style floating panel (Option+Space) for quick math, unit conversions, and live currency conversion.

## Tech Stack

- **Language:** Swift 5.9, macOS 13+
- **UI:** SwiftUI hosted in an AppKit NSPanel (floating, translucent)
- **Architecture:** MVVM — `CalculatorViewModel` drives `CalculatorPanelView`
- **Package Manager:** Swift Package Manager (Package.swift)
- **Dependencies:**
  - [Expression](https://github.com/nicklockwood/Expression) — math expression parsing/evaluation
  - [KeyboardShortcuts](https://github.com/sindresorhus/KeyboardShortcuts) — global hotkey (Option+Space)
- **Currency API:** [Frankfurter](https://api.frankfurter.app) (free, no API key) with 1-hour in-memory cache

## Project Structure

```
Currency_calculator/
├── App/
│   ├── Currency_calculatorApp.swift   # @main entry point
│   └── AppDelegate.swift              # Menu bar setup, hotkey, panel lifecycle
├── Infrastructure/
│   └── FloatingPanel.swift            # NSPanel wrapper with show/hide animations
├── Models/
│   ├── CalculationResult.swift        # Value + display formatting
│   └── InputType.swift                # Parsed input enum (math/unit/currency/mixed)
├── Services/
│   ├── InputParser.swift              # Regex-based input classification & extraction
│   ├── ExpressionEvaluator.swift      # Math eval via Expression library (trig, log, etc.)
│   ├── UnitConversionService.swift    # Foundation Measurement-based conversions
│   ├── CurrencyService.swift          # Actor-isolated async currency API + caching
│   └── ClipboardService.swift         # NSPasteboard helper
├── ViewModels/
│   └── CalculatorViewModel.swift      # Combine-driven reactive evaluation pipeline
├── Views/
│   └── CalculatorPanelView.swift      # Single-field UI with result display
└── Resources/
    ├── Info.plist
    └── Assets.xcassets
```

## Build & Run

```bash
# Build with SPM
swift build

# Build release
swift build -c release

# Open in Xcode (alternative)
open Currency_calculator.xcodeproj
```

The app runs as a menu bar accessory (no dock icon). It uses `.accessory` activation policy.

## Key Patterns

- **Input parsing:** `InputParser` uses regex to classify input as math, unit conversion, currency conversion, or mixed expressions. Mixed expressions substitute conversion results as placeholders into a math template.
- **Reactive evaluation:** `CalculatorViewModel` debounces input (150ms) via Combine and evaluates on every change.
- **Currency is async:** Currency lookups use Swift concurrency (`async/await`) with `Task` cancellation for rapid typing. `CurrencyService` is an `actor` for thread safety.
- **Panel lifecycle:** The floating panel auto-hides on focus loss (`didResignKeyNotification`). Enter copies the result and dismisses. Escape dismisses.
- **Trig functions** use degrees (not radians).

## Supported Conversions

- **Units:** length, temperature, mass, volume, speed, area, duration — via Foundation's `Measurement` API
- **Currencies:** 38 currencies via Frankfurter API (USD, EUR, GBP, JPY, etc.)
- **Mixed expressions:** e.g. `100 USD to EUR + 50` evaluates the conversion then does math

## Code Conventions

- `@MainActor` for UI-bound classes (`AppDelegate`, `CalculatorViewModel`)
- `actor` for thread-safe services (`CurrencyService`)
- No tests currently — be careful with refactors
- No storyboards — everything is programmatic SwiftUI + AppKit
