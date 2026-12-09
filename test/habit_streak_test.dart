import 'package:flutter_test/flutter_test.dart';
import 'package:nex_alexander/providers/habits_provider.dart';

String _daysAgo(int n) {
  final now = DateTime.now();
  return Habit.dayKey(DateTime(now.year, now.month, now.day - n));
}

void main() {
  test('streak counts consecutive days ending today', () {
    final h = Habit(
      id: '1',
      name: 'Workout',
      completions: [_daysAgo(0), _daysAgo(1), _daysAgo(2)],
    );
    expect(h.completedToday(), true);
    expect(h.streak, 3);
  });

  test('streak survives when today is not done yet', () {
    final h = Habit(
      id: '2',
      name: 'Read',
      completions: [_daysAgo(1), _daysAgo(2)],
    );
    expect(h.completedToday(), false);
    expect(h.streak, 2);
  });

  test('streak is zero after a gap', () {
    final h = Habit(id: '3', name: 'Water', completions: [_daysAgo(3)]);
    expect(h.streak, 0);
  });

  test('a gap ends the streak', () {
    final h = Habit(
      id: '4',
      name: 'Walk',
      completions: [_daysAgo(0), _daysAgo(2), _daysAgo(3)],
    );
    expect(h.streak, 1);
  });
}
