import 'dart:math';
import 'package:flutter_test/flutter_test.dart';
import 'package:nex_alexander/services/password_generator.dart';

void main() {
  test('generates the requested length', () {
    expect(PasswordGenerator.generate(length: 16, random: Random(1)).length, 16);
  });

  test('default output has lowercase, uppercase, digit and symbol', () {
    final pw = PasswordGenerator.generate(length: 20, random: Random(2));
    expect(pw, contains(RegExp(r'[a-z]')));
    expect(pw, contains(RegExp(r'[A-Z]')));
    expect(pw, contains(RegExp(r'[0-9]')));
    expect(pw, contains(RegExp(r'[!@#$%^&*()\-_=+\[\]{};:,.?]')));
  });

  test('turning off uppercase, digits and symbols leaves lowercase only', () {
    final pw = PasswordGenerator.generate(
        length: 12, upper: false, digits: false, symbols: false, random: Random(3));
    expect(pw, matches(RegExp(r'^[a-z]+$')));
  });

  test('lengths outside 8 to 64 are reported', () {
    expect(() => PasswordGenerator.generate(length: 7), throwsFormatException);
    expect(() => PasswordGenerator.generate(length: 65), throwsFormatException);
  });

  test('two secure generations are different', () {
    final a = PasswordGenerator.generate(length: 16);
    final b = PasswordGenerator.generate(length: 16);
    expect(a, isNot(b));
  });
}
