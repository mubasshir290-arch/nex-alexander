import 'package:flutter_test/flutter_test.dart';
import 'package:nex_alexander/services/allowed_callers.dart';

void main() {
  test('different formats of the same number match', () {
    expect(normalizeNumber('+91 98765 43210'), '9876543210');
    expect(normalizeNumber('09876543210'), '9876543210');
    expect(normalizeNumber('9876543210'), '9876543210');
  });

  test('short numbers are kept whole', () {
    expect(normalizeNumber('12345'), '12345');
  });

  test('non-digit input becomes empty', () {
    expect(normalizeNumber('Unknown'), '');
  });
}
