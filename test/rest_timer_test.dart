import 'package:flutter_test/flutter_test.dart';
import 'package:nex_alexander/services/rest_timer.dart';

void main() {
  test('formats seconds as minutes and two-digit seconds', () {
    expect(RestTimer.format(90), '1:30');
    expect(RestTimer.format(5), '0:05');
    expect(RestTimer.format(0), '0:00');
  });

  test('negative seconds are reported', () {
    expect(() => RestTimer.format(-1), throwsFormatException);
  });

  test('tick counts down and stops at zero', () {
    expect(RestTimer.tick(3), 2);
    expect(RestTimer.tick(0), 0);
  });

  test('zero is done', () {
    expect(RestTimer.isDone(0), isTrue);
    expect(RestTimer.isDone(1), isFalse);
  });
}
