import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

class Habit {
  final String id;
  final String name;
  final String icon; // SVG asset path or codepoint char
  final Map<String, bool> completions; // 'yyyy-MM-dd' -> true

  Habit({
    required this.id,
    required this.name,
    required this.icon,
    Map<String, bool>? completions,
  }) : completions = completions ?? {};

  bool isCompletedOn(DateTime date) {
    final key = _dateKey(date);
    return completions[key] ?? false;
  }

  void toggleOn(DateTime date) {
    final key = _dateKey(date);
    completions[key] = !(completions[key] ?? false);
  }

  static String _dateKey(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'icon': icon,
        'completions': completions,
      };

  factory Habit.fromJson(Map<String, dynamic> json) => Habit(
        id: json['id'] as String,
        name: json['name'] as String,
        icon: json['icon'] as String,
        completions: (json['completions'] as Map<String, dynamic>?)
                ?.map((k, v) => MapEntry(k, v as bool)) ??
            {},
      );
}

class HabitsProvider extends ChangeNotifier {
  static const _prefsKey = 'nex_habits';
  final _uuid = const Uuid();
  List<Habit> _habits = [];

  List<Habit> get habits => List.unmodifiable(_habits);

  HabitsProvider() {
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_prefsKey);
    if (raw != null) {
      final list = jsonDecode(raw) as List<dynamic>;
      _habits = list.map((e) => Habit.fromJson(e as Map<String, dynamic>)).toList();
    }
    notifyListeners();
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefsKey, jsonEncode(_habits.map((h) => h.toJson()).toList()));
  }

  Future<void> addHabit(String name, String icon) async {
    _habits.add(Habit(id: _uuid.v4(), name: name, icon: icon));
    notifyListeners();
    await _save();
  }

  Future<void> toggleHabit(String id, DateTime date) async {
    final habit = _habits.firstWhere((h) => h.id == id);
    habit.toggleOn(date);
    notifyListeners();
    await _save();
  }

  Future<void> removeHabit(String id) async {
    _habits.removeWhere((h) => h.id == id);
    notifyListeners();
    await _save();
  }
}