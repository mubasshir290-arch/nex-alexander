import 'package:flutter_test/flutter_test.dart';
import 'package:nex_alexander/services/tip_calculator.dart';

void main() {
  test('10% of 1000 is a tip of 100', () {
    expect(TipCalculator.tipAmount(1000, 10), 100);
  });

  test('total adds the tip to the bill', () {
    expect(TipCalculator.totalWithTip(1000, 10), 1100);
    expect(TipCalculator.totalWithTip(200, 15), 230);
  });

  test('tip is rounded to the nearest paisa', () {
    expect(TipCalculator.tipAmount(333, 10), 33.3);
  });

  test('zero bill gives zero tip', () {
    expect(TipCalculator.totalWithTip(0, 20), 0);
  });

  test('negative bill is reported', () {
    expect(() => TipCalculator.tipAmount(-5, 10), throwsFormatException);
  });

  test('negative tip percent is reported', () {
    expect(() => TipCalculator.tipAmount(100, -1), throwsFormatException);
  });
}
