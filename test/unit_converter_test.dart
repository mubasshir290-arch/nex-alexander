import 'package:flutter_test/flutter_test.dart';
import 'package:nex_alexander/services/unit_converter.dart';

Unit _u(UnitGroup g, String id) =>
    UnitConverter.units[g]!.firstWhere((u) => u.id == id);

void main() {
  test('1 mile is 1609.344 metres', () {
    final v = UnitConverter.convert(
        1, UnitGroup.length, _u(UnitGroup.length, 'mi'), _u(UnitGroup.length, 'm'));
    expect(v, closeTo(1609.344, 0.0001));
  });

  test('1 kg is about 2.2046 pounds', () {
    final v = UnitConverter.convert(
        1, UnitGroup.weight, _u(UnitGroup.weight, 'kg'), _u(UnitGroup.weight, 'lb'));
    expect(v, closeTo(2.20462, 0.0001));
  });

  test('1 US gallon is 3.785 litres', () {
    final v = UnitConverter.convert(
        1, UnitGroup.volume, _u(UnitGroup.volume, 'gal'), _u(UnitGroup.volume, 'l'));
    expect(v, closeTo(3.785411784, 0.000001));
  });

  test('212 F is 100 C', () {
    final v = UnitConverter.convert(
        212, UnitGroup.temperature, _u(UnitGroup.temperature, 'f'), _u(UnitGroup.temperature, 'c'));
    expect(v, closeTo(100, 0.0001));
  });

  test('0 C is 273.15 K', () {
    final v = UnitConverter.convert(
        0, UnitGroup.temperature, _u(UnitGroup.temperature, 'c'), _u(UnitGroup.temperature, 'k'));
    expect(v, closeTo(273.15, 0.0001));
  });

  test('converting a unit to itself returns the same value', () {
    final v = UnitConverter.convert(
        42, UnitGroup.weight, _u(UnitGroup.weight, 'g'), _u(UnitGroup.weight, 'g'));
    expect(v, 42);
  });
}
