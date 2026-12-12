import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class WorkoutEntry {
  final String exercise;
  final double weightKg;
  final int reps;

  const WorkoutEntry(this.exercise, this.weightKg, this.reps);

  double get volumeKg => weightKg * reps;

  Map<String, dynamic> toJson() =>
      {'exercise': exercise, 'weight': weightKg, 'reps': reps};

  factory WorkoutEntry.fromJson(Map<String, dynamic> json) => WorkoutEntry(
        json['exercise'] as String,
        (json['weight'] as num).toDouble(),
        json['reps'] as int,
      );
}

class WorkoutLog {
  static const maxReps = 100;
  static const maxWeightKg = 1000.0;
  static const maxNameLength = 40;

  /// Adds a set to the top of the list (newest first).
  static List<WorkoutEntry> add(
      List<WorkoutEntry> entries, String exercise, double weightKg, int reps) {
    final name = exercise.trim();
    if (name.isEmpty) throw const FormatException('Type an exercise name');
    if (name.length > maxNameLength) {
      throw const FormatException(
          'Exercise name must be 40 characters or fewer');
    }
    if (!weightKg.isFinite || weightKg < 0 || weightKg > maxWeightKg) {
      throw const FormatException('Weight must be from 0 to 1000 kg');
    }
    if (reps < 1 || reps > maxReps) {
      throw const FormatException('Reps must be from 1 to 100');
    }
    return [WorkoutEntry(name, weightKg, reps), ...entries];
  }

  static List<WorkoutEntry> remove(List<WorkoutEntry> entries, int index) =>
      [...entries]..removeAt(index);

  static double totalVolume(List<WorkoutEntry> entries) =>
      entries.fold(0.0, (sum, e) => sum + e.volumeKg);

  /// Heaviest weight logged for an exercise name (ignores case). Null if none logged.
  static double? bestWeight(List<WorkoutEntry> entries, String exercise) {
    final name = exercise.trim().toLowerCase();
    double? best;
    for (final e in entries) {
      if (e.exercise.toLowerCase() == name &&
          (best == null || e.weightKg > best)) {
        best = e.weightKg;
      }
    }
    return best;
  }
}

class WorkoutLogStore {
  static const _key = 'workout_log';

  Future<List<WorkoutEntry>> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null) return [];
    final list = jsonDecode(raw) as List<dynamic>;
    return [
      for (final e in list) WorkoutEntry.fromJson(e as Map<String, dynamic>)
    ];
  }

  Future<void> save(List<WorkoutEntry> entries) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
        _key, jsonEncode([for (final e in entries) e.toJson()]));
  }
}
