import 'package:flutter/foundation.dart';
import '../services/subscription_store.dart';

class SubscriptionProvider extends ChangeNotifier {
  List<Subscription> _items = [];
  bool _loaded = false;

  SubscriptionProvider() {
    _init();
  }

  bool get loaded => _loaded;

  List<Subscription> get items => List.unmodifiable(_items);

  double get monthlyTotal => _items.fold(0.0, (sum, e) => sum + e.amount);

  Future<void> _init() async {
    _items = await SubscriptionStore.load();
    _loaded = true;
    notifyListeners();
  }

  Future<void> add({
    required String name,
    required double amount,
    required int renewalDay,
  }) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty || amount <= 0 || renewalDay < 1 || renewalDay > 31) {
      return;
    }
    final item = Subscription(
      id: DateTime.now().microsecondsSinceEpoch,
      name: trimmed,
      amount: amount,
      renewalDay: renewalDay,
    );
    _items = [..._items, item];
    await SubscriptionStore.save(_items);
    notifyListeners();
  }

  Future<void> remove(int id) async {
    _items = _items.where((e) => e.id != id).toList();
    await SubscriptionStore.save(_items);
    notifyListeners();
  }
}
