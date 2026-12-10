import 'package:flutter/foundation.dart';
import '../services/expiry_store.dart';

class ExpiryProvider extends ChangeNotifier {
  List<ExpiryItem> _items = [];
  bool _loaded = false;

  ExpiryProvider() {
    _init();
  }

  bool get loaded => _loaded;

  List<ExpiryItem> get items => List.unmodifiable(_items);

  Future<void> _init() async {
    _items = await ExpiryStore.load();
    _loaded = true;
    notifyListeners();
  }

  Future<void> add({required String name, required DateTime expiresOn}) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    final item = ExpiryItem(
      id: DateTime.now().microsecondsSinceEpoch,
      name: trimmed,
      expiresOn: DateTime(expiresOn.year, expiresOn.month, expiresOn.day),
    );
    _items = [..._items, item];
    await ExpiryStore.save(_items);
    notifyListeners();
  }

  Future<void> remove(int id) async {
    _items = _items.where((e) => e.id != id).toList();
    await ExpiryStore.save(_items);
    notifyListeners();
  }
}
