import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Habit {
  final String id;
  final String name;
  final List<String> completions;
  Habit({required this.id, required this.name, List<String>? completions})
      : completions = completions ?? [];

  bool completedToday() {
    final today = DateTime.now().toIso8601String().substring(0, 10);
    return completions.contains(today);
  }

  Map<String, dynamic> toJson() => {'id': id, 'name': name, 'completions': completions};
  factory Habit.fromJson(Map<String, dynamic> j) =>
      Habit(id: j['id'], name: j['name'], completions: List<String>.from(j['completions'] ?? []));
}

class HabitsProvider extends ChangeNotifier {
  final List<Habit> _habits = [];
  List<Habit> get habits => List.unmodifiable(_habits);

  HabitsProvider() { _load(); }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('habits');
    if (raw != null) {
      final list = jsonDecode(raw) as List;
      _habits.addAll(list.map((e) => Habit.fromJson(e)));
      notifyListeners();
    }
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('habits', jsonEncode(_habits.map((h) => h.toJson()).toList()));
  }

  Future<void> add(String name) async {
    _habits.add(Habit(id: DateTime.now().millisecondsSinceEpoch.toString(), name: name));
    notifyListeners();
    await _save();
  }

  Future<void> complete(String id) async {
    final h = _habits.firstWhere((h) => h.id == id);
    if (!h.completedToday()) {
      h.completions.add(DateTime.now().toIso8601String().substring(0, 10));
      notifyListeners();
      await _save();
    }
  }

  Future<void> delete(String id) async {
    _habits.removeWhere((h) => h.id == id);
    notifyListeners();
    await _save();
  }
}
