import 'package:flutter_test/flutter_test.dart';
import 'package:nex_alexander/services/password_strength.dart';

void main() {
  test('empty input is very weak', () {
    expect(PasswordStrength.check('').level, StrengthLevel.veryWeak);
  });

  test('a common password is very weak', () {
    expect(PasswordStrength.check('password').level, StrengthLevel.veryWeak);
  });

  test('a short simple password is weak or worse', () {
    final level = PasswordStrength.check('abcdefg').level;
    expect(level.index <= StrengthLevel.weak.index, true);
  });

  test('a long mixed password is strong or very strong', () {
    final level = PasswordStrength.check('T7#kq!vR2m@Lz9px').level;
    expect(level.index >= StrengthLevel.strong.index, true);
  });

  test('repeated characters lower the score', () {
    final plain = PasswordStrength.check('Xq7!Lm2#Pv9@').estimatedBits;
    final repeated = PasswordStrength.check('Xq7!Lmmmm2#Pv9@').estimatedBits;
    expect(repeated < plain, true);
  });

  test('short passwords get a length tip', () {
    final tips = PasswordStrength.check('Ab1!').tips;
    expect(tips.any((t) => t.contains('12 characters')), true);
  });
}
