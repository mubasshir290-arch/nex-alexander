import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class FinanceEntry {
  final int id;
  final bool isIncome;
  final double amount;
  final String category;
  final String note;
  final DateTime date;

  const FinanceEntry({
    required this.id,
    required this.isIncome,
    required this.amount,
    required this.category,
    required this.note,
    required this.date,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'income': isIncome,
        'amount': amount,
        'category': category,
        'note': note,
        'date': date.millisecondsSinceEpoch,
      };

  factory FinanceEntry.fromJson(Map<String, dynamic> m) => FinanceEntry(
        id: m['id'] as int,
        isIncome: m['income'] as bool,
        amount: (m['amount'] as num).toDouble(),
        category: m['category'] as String,
        note: m['note'] as String,
        date: DateTime.fromMillisecondsSinceEpoch(m['date'] as int),
      );
}

class MonthSummary {
  final double income;
  final double expenses;
  final Map<String, double> expenseByCategory;

  const MonthSummary({
    required this.income,
    required this.expenses,
    required this.expenseByCategory,
  });

  double get profit => income - expenses;

  static MonthSummary of(List<FinanceEntry> entries, int year, int month) {
    var income = 0.0;
    var expenses = 0.0;
    final byCategory = <String, double>{};
    for (final e in entries) {
      if (e.date.year != year || e.date.month != month) continue;
      if (e.isIncome) {
        income += e.amount;
      } else {
        expenses += e.amount;
        byCategory[e.category] = (byCategory[e.category] ?? 0) + e.amount;
      }
    }
    return MonthSummary(
      income: income,
      expenses: expenses,
      expenseByCategory: byCategory,
    );
  }
}

double incomeOn(List<FinanceEntry> entries, DateTime day) {
  var total = 0.0;
  for (final e in entries) {
    if (!e.isIncome) continue;
    if (e.date.year == day.year &&
        e.date.month == day.month &&
        e.date.day == day.day) {
      total += e.amount;
    }
  }
  return total;
}

class FinanceStore {
  static const _key = 'finance_entries';
  static const _targetKey = 'daily_income_target';

  static Future<double> loadTarget() async {
    final p = await SharedPreferences.getInstance();
    return p.getDouble(_targetKey) ?? 0;
  }

  static Future<void> saveTarget(double value) async {
    final p = await SharedPreferences.getInstance();
    await p.setDouble(_targetKey, value < 0 ? 0 : value);
  }

  static Future<List<FinanceEntry>> load() async {
    final p = await SharedPreferences.getInstance();
    final raw = p.getString(_key);
    if (raw == null || raw.isEmpty) return [];
    final list = jsonDecode(raw) as List;
    final entries = list
        .map((e) => FinanceEntry.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
    entries.sort((a, b) => b.date.compareTo(a.date));
    return entries;
  }

  static Future<void> save(List<FinanceEntry> entries) async {
    final p = await SharedPreferences.getInstance();
    await p.setString(
        _key, jsonEncode(entries.map((e) => e.toJson()).toList()));
  }
}
