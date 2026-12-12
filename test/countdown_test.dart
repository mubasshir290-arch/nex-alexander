import 'package:flutter_test/flutter_test.dart';
import 'package:nex_alexander/services/countdown.dart';

void main() {
  test('days until a future date', () {
    expect(Countdown.daysUntil(DateTime(2027, 1, 1), DateTime(2026, 12, 12)), 20);
  });

  test('same day is zero', () {
    expect(Countdown.daysUntil(DateTime(2026, 12, 12), DateTime(2026, 12, 12, 18, 30)), 0);
  });

  test('a past date is negative', () {
    expect(Countdown.daysUntil(DateTime(2026, 12, 7), DateTime(2026, 12, 12)), -5);
  });

  test('labels for today, tomorrow, yesterday, future and past', () {
    expect(Countdown.label(0), 'Today');
    expect(Countdown.label(1), 'Tomorrow');
    expect(Countdown.label(-1), 'Yesterday');
    expect(Countdown.label(5), 'days to go');
    expect(Countdown.label(-5), 'days ago');
  });
}
