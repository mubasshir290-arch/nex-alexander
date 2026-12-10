import 'package:flutter/foundation.dart';
import '../services/fact_extractor.dart';
import '../services/memory_store.dart';

/// App-facing wrapper around the permanent memory. Read and add only:
/// there is no way to remove or change a memory from here either.
class MemoryProvider extends ChangeNotifier {
  MemoryStore? _store;
  late final Future<void> ready;

  MemoryProvider({Future<MemoryStore> Function()? opener}) {
    ready = _init(opener ?? MemoryStore.openDefault);
  }

  Future<void> _init(Future<MemoryStore> Function() opener) async {
    try {
      _store = await opener();
    } catch (_) {
      _store = null;
    }
    notifyListeners();
  }

  bool get available => _store != null;
  int get count => _store?.count ?? 0;

  /// Newest first.
  List<MemoryEntry> get timeline =>
      (_store?.entries ?? const <MemoryEntry>[]).reversed.toList();

  List<MemoryEntry> get facts => _store?.currentFacts() ?? const [];

  List<MemoryEntry> search(String query) => _store?.search(query) ?? const [];

  Future<void> recordUser(String text) async {
    final store = _store;
    if (store == null || text.trim().isEmpty) return;
    try {
      await store.append(MemoryKind.userMessage, text.trim());
      final current = {for (final f in store.currentFacts()) f.key!: f.text};
      for (final fact in FactExtractor.extract(text)) {
        // Only record a fact when it is new or changed; old versions stay.
        if (current[fact.key] == fact.value) continue;
        await store.append(MemoryKind.fact, fact.value, key: fact.key);
        current[fact.key] = fact.value;
      }
    } catch (_) {}
    notifyListeners();
  }

  /// Incoming-call events and notes on calls. Newest first.
  List<MemoryEntry> get calls =>
      timeline.where((e) => e.kind == MemoryKind.call).toList();

  Future<void> recordCall(String text) async {
    final store = _store;
    if (store == null || text.trim().isEmpty) return;
    try {
      await store.append(MemoryKind.call, text.trim());
    } catch (_) {}
    notifyListeners();
  }

  Future<void> recordNex(String text) async {
    final store = _store;
    if (store == null || text.trim().isEmpty) return;
    try {
      await store.append(MemoryKind.nexMessage, text.trim());
    } catch (_) {}
    notifyListeners();
  }
}
