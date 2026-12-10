import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class ExpiryItem {
  final int id;
  final String name;
  final DateTime expiresOn;

  const ExpiryItem({
    required this.id,
    required this.name,
    required this.expiresOn,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'expiresOn': expiresOn.millisecondsSinceEpoch,
      };

  factory ExpiryItem.fromJson(Map<String, dynamic> m) => ExpiryItem(
        id: m['id'] as int,
        name: m['name'] as String,
        expiresOn: DateTime.fromMillisecondsSinceEpoch(m['expiresOn'] as int),
      );
}

int daysLeft(DateTime expiresOn, DateTime now) {
  final today = DateTime(now.year, now.month, now.day);
  final day = DateTime(expiresOn.year, expiresOn.month, expiresOn.day);
  return day.difference(today).inDays;
}

class ExpiryStore {
  static const _key = 'expiry_items';

  static Future<List<ExpiryItem>> load() async {
    final p = await SharedPreferences.getInstance();
    final raw = p.getString(_key);
    if (raw == null || raw.isEmpty) return [];
    final list = jsonDecode(raw) as List;
    return list
        .map((e) => ExpiryItem.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  static Future<void> save(List<ExpiryItem> items) async {
    final p = await SharedPreferences.getInstance();
    await p.setString(
        _key, jsonEncode(items.map((e) => e.toJson()).toList()));
  }
}
