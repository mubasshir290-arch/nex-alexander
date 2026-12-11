import 'package:flutter_test/flutter_test.dart';
import 'package:nex_alexander/services/lap_timer.dart';

void main() {
  test('formats minutes, seconds and hundredths', () {
    expect(LapTimer.format(const Duration(seconds: 65, milliseconds: 40)), '01:05.04');
  });

  test('zero shows all zeros', () {
    expect(LapTimer.format(Duration.zero), '00:00.00');
  });

  test('hours are shown when there are any', () {
    expect(
        LapTimer.format(const Duration(hours: 1, minutes: 2, seconds: 3, milliseconds: 50)),
        '1:02:03.05');
  });

  test('splits turn running totals into each lap', () {
    final splits = LapTimer.splits(const [
      Duration(seconds: 1),
      Duration(seconds: 3),
      Duration(seconds: 6),
    ]);
    expect(splits, const [
      Duration(seconds: 1),
      Duration(seconds: 2),
      Duration(seconds: 3),
    ]);
  });

  test('no laps gives no splits', () {
    expect(LapTimer.splits([]), isEmpty);
  });
}
