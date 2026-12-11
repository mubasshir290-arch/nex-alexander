import 'package:flutter_test/flutter_test.dart';
import 'package:nex_alexander/services/unit_price.dart';

void main() {
  test('price per unit divides price by quantity', () {
    expect(UnitPrice.perUnit(100, 500), closeTo(0.2, 0.000001));
  });

  test('negative price and zero quantity are reported', () {
    expect(() => UnitPrice.perUnit(-1, 500), throwsFormatException);
    expect(() => UnitPrice.perUnit(100, 0), throwsFormatException);
  });

  test('cheaper returns the index of the cheaper product', () {
    expect(UnitPrice.cheaper(0.2, 0.3), 0);
    expect(UnitPrice.cheaper(0.3, 0.2), 1);
  });

  test('equal prices return -1', () {
    expect(UnitPrice.cheaper(0.25, 0.25), -1);
  });

  test('savings percent compares against the dearer price', () {
    expect(UnitPrice.savingsPercent(0.3, 0.2), closeTo(33.33, 0.01));
  });

  test('savings percent with a zero dearer price is reported', () {
    expect(() => UnitPrice.savingsPercent(0, 0), throwsFormatException);
  });
}
