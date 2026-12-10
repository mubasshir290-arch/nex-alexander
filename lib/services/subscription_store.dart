import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class Subscription {
  final int id;
  final String name;
  final double amount;
  final int renewalDay;

  const Subscription({
    required this.id,
    required this.name,
    required this.amount,
    required this.renewalDay,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'amount': amount,
        'renewalDay': renewalDay,
      };

  factory Subscription.fromJson(Map<String, dynamic> m) => Subscription(
        id: m['id'] as int,
        name: m['name'] as String,
        amount: (m['amount'] as num).toDouble(),
        renewalDay: m['renewalDay'] as int,
      );
}

int daysUntilRenewal(int renewalDay, DateTime now) {
  final today = DateTime(now.year, now.month, now.day);

  DateTime renewalIn(int year, int month) {
    final last = DateTime(year, month + 1, 0).day;
    return DateTime(year, month, renewalDay > last ? last : renewalDay);
  }

  var next = renewalIn(today.year, today.month);
  if (next.isBefore(today)) {
    next = renewalIn(today.year, today.month + 1);
  }
  return next.difference(today).inDays;
}

class SubscriptionStore {
  static const _key = 'subscriptions';

  static Future<List<Subscription>> load() async {
    final p = await SharedPreferences.getInstance();
    final raw = p.getString(_key);
    if (raw == null || raw.isEmpty) return [];
    final list = jsonDecode(raw) as List;
    return list
        .map((e) => Subscription.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  static Future<void> save(List<Subscription> items) async {
    final p = await SharedPreferences.getInstance();
    await p.setString(
        _key, jsonEncode(items.map((e) => e.toJson()).toList()));
  }
}
