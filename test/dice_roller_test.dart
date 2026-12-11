import 'dart:math';
import 'package:flutter_test/flutter_test.dart';
import 'package:nex_alexander/services/dice_roller.dart';

void main() {
  test('rolls the requested number of dice, each within range', () {
    final rolls = DiceRoller.roll(count: 3, sides: 6, random: Random(5));
    expect(rolls.length, 3);
    expect(rolls, everyElement(allOf(greaterThanOrEqualTo(1), lessThanOrEqualTo(6))));
  });

  test('total adds up every die', () {
    expect(DiceRoller.total([2, 5, 6]), 13);
    expect(DiceRoller.total([]), 0);
  });

  test('zero or too many dice is reported', () {
    expect(() => DiceRoller.roll(count: 0, sides: 6), throwsFormatException);
    expect(() => DiceRoller.roll(count: 11, sides: 6), throwsFormatException);
  });

  test('a die with fewer than 2 sides is reported', () {
    expect(() => DiceRoller.roll(count: 1, sides: 1), throwsFormatException);
  });
}
