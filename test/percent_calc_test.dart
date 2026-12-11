import 'package:flutter_test/flutter_test.dart';
import 'package:nex_alexander/services/percent_calc.dart';

void main() {
  test('percent of a number', () {
    expect(PercentCalc.percentOf(20, 250), 50);
  });

  test('one number as a percent of another', () {
    expect(PercentCalc.whatPercent(25, 200), 12.5);
  });

  test('percentage change, up and down', () {
    expect(PercentCalc.change(200, 250), 25);
    expect(PercentCalc.change(100, 80), -20);
  });

  test('a zero whole is reported', () {
    expect(() => PercentCalc.whatPercent(5, 0), throwsFormatException);
  });

  test('a zero starting value is reported', () {
    expect(() => PercentCalc.change(0, 5), throwsFormatException);
  });
}
