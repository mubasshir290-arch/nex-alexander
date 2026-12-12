import 'package:flutter_test/flutter_test.dart';
import 'package:nex_alexander/services/workout_log.dart';

void main() {
  test('adds a trimmed set to the top of the list', () {
    var entries = WorkoutLog.add([], '  Squat ', 80, 5);
    entries = WorkoutLog.add(entries, 'Bench', 60, 8);
    expect(entries.map((e) => e.exercise), ['Bench', 'Squat']);
  });

  test('empty exercise name is reported', () {
    expect(() => WorkoutLog.add([], '   ', 60, 5), throwsFormatException);
  });

  test('a name over 40 characters is reported', () {
    expect(() => WorkoutLog.add([], 'x' * 41, 60, 5), throwsFormatException);
  });

  test('bad weight is reported, including non-finite values', () {
    expect(() => WorkoutLog.add([], 'Squat', -1, 5), throwsFormatException);
    expect(() => WorkoutLog.add([], 'Squat', 1001, 5), throwsFormatException);
    expect(() => WorkoutLog.add([], 'Squat', double.nan, 5),
        throwsFormatException);
    expect(() => WorkoutLog.add([], 'Squat', double.infinity, 5),
        throwsFormatException);
  });

  test('reps outside 1 to 100 are reported', () {
    expect(() => WorkoutLog.add([], 'Squat', 60, 0), throwsFormatException);
    expect(() => WorkoutLog.add([], 'Squat', 60, 101), throwsFormatException);
  });

  test('volume is weight times reps', () {
    expect(const WorkoutEntry('Squat', 60, 5).volumeKg, 300);
  });

  test('total volume adds every set', () {
    final entries = [
      const WorkoutEntry('Squat', 60, 5),
      const WorkoutEntry('Bench', 40, 10),
    ];
    expect(WorkoutLog.totalVolume(entries), 700);
  });

  test('best weight ignores case and returns null when nothing matches', () {
    final entries = [
      const WorkoutEntry('Squat', 60, 5),
      const WorkoutEntry('squat', 80, 3),
    ];
    expect(WorkoutLog.bestWeight(entries, 'SQUAT'), 80);
    expect(WorkoutLog.bestWeight(entries, 'Bench'), isNull);
  });

  test('remove deletes the set at that index', () {
    final entries = [
      const WorkoutEntry('Squat', 60, 5),
      const WorkoutEntry('Bench', 40, 10),
    ];
    expect(WorkoutLog.remove(entries, 0).map((e) => e.exercise), ['Bench']);
  });

  test('a set survives a JSON round trip', () {
    const entry = WorkoutEntry('Deadlift', 100, 3);
    final back = WorkoutEntry.fromJson(entry.toJson());
    expect(back.exercise, 'Deadlift');
    expect(back.weightKg, 100);
    expect(back.reps, 3);
  });
}
