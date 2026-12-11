import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class ShoppingItem {
  final String name;
  final bool done;

  const ShoppingItem(this.name, {this.done = false});

  ShoppingItem toggled() => ShoppingItem(name, done: !done);

  Map<String, dynamic> toJson() => {'name': name, 'done': done};

  factory ShoppingItem.fromJson(Map<String, dynamic> json) =>
      ShoppingItem(json['name'] as String, done: json['done'] as bool? ?? false);
}

class ShoppingList {
  static List<ShoppingItem> add(List<ShoppingItem> items, String raw) {
    final name = raw.trim();
    if (name.isEmpty) throw const FormatException('Type an item name');
    final exists = items.any((i) => i.name.toLowerCase() == name.toLowerCase());
    if (exists) throw const FormatException('Already on the list');
    return [...items, ShoppingItem(name)];
  }

  static List<ShoppingItem> toggle(List<ShoppingItem> items, int index) => [
        for (var i = 0; i < items.length; i++) i == index ? items[i].toggled() : items[i],
      ];

  static List<ShoppingItem> remove(List<ShoppingItem> items, int index) =>
      [...items]..removeAt(index);

  static int remaining(List<ShoppingItem> items) => items.where((i) => !i.done).length;
}

class ShoppingListStore {
  static const _key = 'shopping_list';

  Future<List<ShoppingItem>> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null) return [];
    final list = jsonDecode(raw) as List<dynamic>;
    return [for (final e in list) ShoppingItem.fromJson(e as Map<String, dynamic>)];
  }

  Future<void> save(List<ShoppingItem> items) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, jsonEncode([for (final i in items) i.toJson()]));
  }
}
