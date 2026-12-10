import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';

enum MemoryKind { userMessage, nexMessage, fact, call }

class MemoryEntry {
  final int id;
  final DateTime time;
  final MemoryKind kind;
  final String text;

  /// Only for facts: what the fact is about (e.g. "name", "likes:pizza").
  final String? key;

  const MemoryEntry({
    required this.id,
    required this.time,
    required this.kind,
    required this.text,
    this.key,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        't': time.toIso8601String(),
        'k': kind.name,
        'x': text,
        if (key != null) 'key': key,
      };

  static MemoryEntry? tryParse(String line) {
    try {
      final j = jsonDecode(line) as Map<String, dynamic>;
      final kind = MemoryKind.values.firstWhere((k) => k.name == j['k']);
      return MemoryEntry(
        id: j['id'] as int,
        time: DateTime.parse(j['t'] as String),
        kind: kind,
        text: j['x'] as String,
        key: j['key'] as String?,
      );
    } catch (_) {
      return null;
    }
  }
}

/// Permanent, append-only memory kept in one JSON-lines file.
///
/// There is deliberately no API to edit or delete an entry: Nex never
/// forgets. Changed facts are recorded as new entries, so history stays.
class MemoryStore {
  final File _file;
  final List<MemoryEntry> _entries = [];
  int _nextId = 1;
  Future<void> _writeChain = Future<void>.value();

  MemoryStore._(this._file);

  static Future<MemoryStore> openDefault() async {
    final dir = await getApplicationDocumentsDirectory();
    return open(File('${dir.path}/nex_memory.jsonl'));
  }

  static Future<MemoryStore> open(File file) async {
    final store = MemoryStore._(file);
    await store._load();
    return store;
  }

  Future<void> _load() async {
    if (!await _file.exists()) return;
    final lines = await _file.readAsLines();
    for (final line in lines) {
      if (line.trim().isEmpty) continue;
      final e = MemoryEntry.tryParse(line);
      // A damaged line is skipped, never rewritten or removed from the file.
      if (e == null) continue;
      _entries.add(e);
      if (e.id >= _nextId) _nextId = e.id + 1;
    }
  }

  /// Oldest first. Read-only view.
  List<MemoryEntry> get entries => List.unmodifiable(_entries);

  int get count => _entries.length;

  Future<MemoryEntry> append(
    MemoryKind kind,
    String text, {
    String? key,
    DateTime? time,
  }) {
    final entry = MemoryEntry(
      id: _nextId++,
      time: time ?? DateTime.now(),
      kind: kind,
      text: text,
      key: key,
    );
    _entries.add(entry);
    final line = '${jsonEncode(entry.toJson())}\n';
    _writeChain = _writeChain.then((_) async {
      try {
        await _file.writeAsString(line, mode: FileMode.append, flush: true);
      } catch (_) {
        // The entry stays in memory for this session; a later append retries
        // the file independently.
      }
    });
    return _writeChain.then((_) => entry);
  }

  /// Newest-first entries whose text matches the query words.
  List<MemoryEntry> search(String query, {int limit = 100}) {
    final words = query
        .toLowerCase()
        .split(RegExp(r'\s+'))
        .where((w) => w.length >= 2)
        .toList();
    if (words.isEmpty) return const [];
    final scored = <MapEntry<MemoryEntry, int>>[];
    for (final e in _entries) {
      final t = e.text.toLowerCase();
      var score = 0;
      for (final w in words) {
        if (t.contains(w)) score++;
      }
      if (score > 0) scored.add(MapEntry(e, score));
    }
    scored.sort((a, b) {
      final byScore = b.value.compareTo(a.value);
      return byScore != 0 ? byScore : b.key.id.compareTo(a.key.id);
    });
    return scored.take(limit).map((s) => s.key).toList();
  }

  /// Latest fact for each key, newest first.
  List<MemoryEntry> currentFacts() {
    final latest = <String, MemoryEntry>{};
    for (final e in _entries) {
      if (e.kind == MemoryKind.fact && e.key != null) latest[e.key!] = e;
    }
    final list = latest.values.toList()..sort((a, b) => b.id.compareTo(a.id));
    return list;
  }
}
