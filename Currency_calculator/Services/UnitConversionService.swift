import Foundation

struct UnitConversionService {

    func convert(_ value: Double, from fromString: String, to toString: String) -> CalculationResult? {
        guard let fromUnit = parseUnit(fromString),
              let toUnit = parseUnit(toString),
              type(of: fromUnit) == type(of: toUnit) else {
            return nil
        }

        let measurement = Measurement(value: value, unit: fromUnit)
        let converted = measurement.converted(to: toUnit)
        return CalculationResult(value: converted.value, displaySuffix: toString)
    }

    func canConvert(from: String, to: String) -> Bool {
        guard let fromUnit = parseUnit(from),
              let toUnit = parseUnit(to) else {
            return false
        }
        return type(of: fromUnit) == type(of: toUnit)
    }

    private func parseUnit(_ string: String) -> Dimension? {
        let s = string.lowercased()

        // Length
        switch s {
        case "km", "kilometer", "kilometers": return UnitLength.kilometers
        case "m", "meter", "meters": return UnitLength.meters
        case "cm", "centimeter", "centimeters": return UnitLength.centimeters
        case "mm", "millimeter", "millimeters": return UnitLength.millimeters
        case "mi", "mile", "miles": return UnitLength.miles
        case "yd", "yard", "yards": return UnitLength.yards
        case "ft", "foot", "feet": return UnitLength.feet
        case "in", "inch", "inches": return UnitLength.inches
        default: break
        }

        // Temperature
        switch s {
        case "celsius", "c": return UnitTemperature.celsius
        case "fahrenheit", "f": return UnitTemperature.fahrenheit
        case "kelvin", "k": return UnitTemperature.kelvin
        default: break
        }

        // Mass
        switch s {
        case "kg", "kilogram", "kilograms": return UnitMass.kilograms
        case "g", "gram", "grams": return UnitMass.grams
        case "mg", "milligram", "milligrams": return UnitMass.milligrams
        case "lb", "lbs", "pound", "pounds": return UnitMass.pounds
        case "oz", "ounce", "ounces": return UnitMass.ounces
        case "ton", "tons": return UnitMass.metricTons
        default: break
        }

        // Volume
        switch s {
        case "l", "liter", "liters", "litre", "litres": return UnitVolume.liters
        case "ml", "milliliter", "milliliters": return UnitVolume.milliliters
        case "gal", "gallon", "gallons": return UnitVolume.gallons
        case "qt", "quart", "quarts": return UnitVolume.quarts
        case "pt", "pint", "pints": return UnitVolume.pints
        case "cup", "cups": return UnitVolume.cups
        case "tbsp", "tablespoon", "tablespoons": return UnitVolume.tablespoons
        case "tsp", "teaspoon", "teaspoons": return UnitVolume.teaspoons
        default: break
        }

        // Speed
        switch s {
        case "kph", "kmh": return UnitSpeed.kilometersPerHour
        case "mph": return UnitSpeed.milesPerHour
        case "mps": return UnitSpeed.metersPerSecond
        case "knots", "knot": return UnitSpeed.knots
        default: break
        }

        // Area
        switch s {
        case "sqm", "sqmeter": return UnitArea.squareMeters
        case "sqkm": return UnitArea.squareKilometers
        case "sqmi": return UnitArea.squareMiles
        case "sqft": return UnitArea.squareFeet
        case "sqyd": return UnitArea.squareYards
        case "acre", "acres": return UnitArea.acres
        case "hectare", "hectares", "ha": return UnitArea.hectares
        default: break
        }

        // Duration
        switch s {
        case "sec", "second", "seconds": return UnitDuration.seconds
        case "min", "minute", "minutes": return UnitDuration.minutes
        case "hr", "hour", "hours": return UnitDuration.hours
        default: break
        }

        return nil
    }
}
