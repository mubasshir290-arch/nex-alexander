import 'package:shared_preferences/shared_preferences.dart';

String normalizeNumber(String raw) {
  final digits = raw.replaceAll(RegExp(r'\D'), '');
  return digits.length <= 10 ? digits : digits.substring(digits.length - 10);
}

class AllowedCallers {
  static const _key = 'allowed_callers';

  static Future<List<String>> load() async {
    final p = await SharedPreferences.getInstance();
    return p.getStringList(_key) ?? <String>[];
  }

  static Future<bool> isAllowed(String number) async {
    final n = normalizeNumber(number);
    if (n.isEmpty) return false;
    return (await load()).contains(n);
  }

  static Future<List<String>> add(String number) async {
    final n = normalizeNumber(number);
    final list = await load();
    if (n.length >= 6 && !list.contains(n)) {
      list.add(n);
      final p = await SharedPreferences.getInstance();
      await p.setStringList(_key, list);
    }
    return list;
  }

  static Future<List<String>> remove(String number) async {
    final list = await load();
    list.remove(normalizeNumber(number));
    final p = await SharedPreferences.getInstance();
    await p.setStringList(_key, list);
    return list;
  }
}
