import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Note {
  final String id;
  String text;
  DateTime updatedAt;
  bool pinned;

  Note({
    required this.id,
    required this.text,
    DateTime? updatedAt,
    this.pinned = false,
  }) : updatedAt = updatedAt ?? DateTime.now();

  List<String> get _lines => text.trim().split('\n');

  String get title {
    final first = _lines.first.trim();
    return first.isEmpty ? 'New note' : first;
  }

  String get preview {
    for (final l in _lines.skip(1)) {
      if (l.trim().isNotEmpty) return l.trim();
    }
    return '';
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'text': text,
        'updatedAt': updatedAt.toIso8601String(),
        'pinned': pinned,
      };

  factory Note.fromJson(Map<String, dynamic> j) => Note(
        id: j['id'] as String,
        text: (j['text'] ?? '') as String,
        updatedAt: DateTime.tryParse((j['updatedAt'] ?? '') as String),
        pinned: (j['pinned'] ?? false) as bool,
      );
}

class NotesProvider extends ChangeNotifier {
  static const _key = 'notes';
  final List<Note> _notes = [];

  /// Pinned first, then most recently edited.
  List<Note> get notes {
    final list = List<Note>.from(_notes);
    list.sort((a, b) {
      if (a.pinned != b.pinned) return a.pinned ? -1 : 1;
      return b.updatedAt.compareTo(a.updatedAt);
    });
    return list;
  }

  late final Future<void> loaded;

  NotesProvider() {
    loaded = _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null) return;
    try {
      final list = jsonDecode(raw) as List;
      _notes
        ..clear()
        ..addAll(list.map((e) => Note.fromJson(e as Map<String, dynamic>)));
      notifyListeners();
    } catch (_) {
      // Corrupt data: start empty rather than crash.
    }
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
        _key, jsonEncode(_notes.map((n) => n.toJson()).toList()));
  }

  Note add(String text) {
    final n = Note(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      text: text,
    );
    _notes.add(n);
    notifyListeners();
    _save();
    return n;
  }

  void update(String id, String text) {
    final i = _notes.indexWhere((n) => n.id == id);
    if (i < 0) return;
    if (_notes[i].text == text) return;
    _notes[i].text = text;
    _notes[i].updatedAt = DateTime.now();
    notifyListeners();
    _save();
  }

  bool togglePin(String id) {
    final i = _notes.indexWhere((n) => n.id == id);
    if (i < 0) return false;
    _notes[i].pinned = !_notes[i].pinned;
    notifyListeners();
    _save();
    return _notes[i].pinned;
  }

  void delete(String id) {
    _notes.removeWhere((n) => n.id == id);
    notifyListeners();
    _save();
  }
}
