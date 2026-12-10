import 'package:flutter_test/flutter_test.dart';
import 'package:nex_alexander/services/calculator.dart';

void main() {
  test('respects operator precedence', () {
    expect(Calculator.evaluate('2+3*4'), 14);
  });

  test('brackets change the order', () {
    expect(Calculator.evaluate('(2+3)*4'), 20);
  });

  test('division and decimals', () {
    expect(Calculator.evaluate('7/2'), 3.5);
  });

  test('unary minus works', () {
    expect(Calculator.evaluate('-5+10'), 5);
  });

  test('× and ÷ symbols are accepted', () {
    expect(Calculator.evaluate('6×7÷2'), 21);
  });

  test('division by zero is reported', () {
    expect(() => Calculator.evaluate('1/0'), throwsFormatException);
  });

  test('missing bracket is reported', () {
    expect(() => Calculator.evaluate('(2+3'), throwsFormatException);
  });

  test('format drops trailing zeros', () {
    expect(Calculator.format(2.5), '2.5');
    expect(Calculator.format(4), '4');
  });
}
