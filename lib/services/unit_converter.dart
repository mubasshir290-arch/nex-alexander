enum UnitGroup { length, weight, volume, temperature }

class Unit {
  final String id;
  final String label;
  final double toBase;
  const Unit(this.id, this.label, this.toBase);
}

class UnitConverter {
  static const Map<UnitGroup, List<Unit>> units = {
    UnitGroup.length: [
      Unit('mm', 'Millimetre', 0.001),
      Unit('cm', 'Centimetre', 0.01),
      Unit('m', 'Metre', 1),
      Unit('km', 'Kilometre', 1000),
      Unit('in', 'Inch', 0.0254),
      Unit('ft', 'Foot', 0.3048),
      Unit('yd', 'Yard', 0.9144),
      Unit('mi', 'Mile', 1609.344),
    ],
    UnitGroup.weight: [
      Unit('mg', 'Milligram', 0.001),
      Unit('g', 'Gram', 1),
      Unit('kg', 'Kilogram', 1000),
      Unit('oz', 'Ounce', 28.349523125),
      Unit('lb', 'Pound', 453.59237),
    ],
    UnitGroup.volume: [
      Unit('ml', 'Millilitre', 0.001),
      Unit('l', 'Litre', 1),
      Unit('tsp', 'Teaspoon (US)', 0.00492892),
      Unit('tbsp', 'Tablespoon (US)', 0.0147868),
      Unit('cup', 'Cup (US)', 0.236588),
      Unit('floz', 'Fluid ounce (US)', 0.0295735),
      Unit('gal', 'Gallon (US)', 3.785411784),
    ],
    UnitGroup.temperature: [
      Unit('c', 'Celsius', 0),
      Unit('f', 'Fahrenheit', 0),
      Unit('k', 'Kelvin', 0),
    ],
  };

  static String groupName(UnitGroup g) {
    switch (g) {
      case UnitGroup.length:
        return 'Length';
      case UnitGroup.weight:
        return 'Weight';
      case UnitGroup.volume:
        return 'Volume';
      case UnitGroup.temperature:
        return 'Temperature';
    }
  }

  static double convert(double value, UnitGroup group, Unit from, Unit to) {
    if (group == UnitGroup.temperature) {
      final celsius = _toCelsius(value, from.id);
      return _fromCelsius(celsius, to.id);
    }
    return value * from.toBase / to.toBase;
  }

  static double _toCelsius(double v, String id) {
    switch (id) {
      case 'f':
        return (v - 32) * 5 / 9;
      case 'k':
        return v - 273.15;
      default:
        return v;
    }
  }

  static double _fromCelsius(double c, String id) {
    switch (id) {
      case 'f':
        return c * 9 / 5 + 32;
      case 'k':
        return c + 273.15;
      default:
        return c;
    }
  }
}
