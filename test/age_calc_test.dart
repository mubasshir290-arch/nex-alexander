import 'package:flutter_test/flutter_test.dart';
import 'package:nex_alexander/services/age_calc.dart';

void main() {
  test('age in years, months and days', () {
    final age = AgeCalc.between(DateTime(2000, 5, 20), DateTime(2026, 12, 12));
    expect(age.years, 26);
    expect(age.months, 6);
    expect(age.days, 22);
  });

  test('month-end birth dates are clamped to the shorter month', () {
    final age = AgeCalc.between(DateTime(2000, 1, 31), DateTime(2000, 3, 1));
    expect(age.years, 0);
    expect(age.months, 1);
    expect(age.days, 1);
  });

  test('leap-day birth date in a non-leap year', () {
    final age = AgeCalc.between(DateTime(2000, 2, 29), DateTime(2001, 2, 28));
    expect(age.years, 0);
    expect(age.months, 11);
    expect(age.days, 30);
  });

  test('same day gives zero', () {
    final age = AgeCalc.between(DateTime(2020, 4, 4), DateTime(2020, 4, 4));
    expect(age.years, 0);
    expect(age.months, 0);
    expect(age.days, 0);
  });

  test('a future birth date is reported', () {
    expect(() => AgeCalc.between(DateTime(2030, 1, 1), DateTime(2026, 1, 1)),
        throwsFormatException);
  });
}
