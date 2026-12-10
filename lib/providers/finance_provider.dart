import 'package:flutter/foundation.dart';
import '../services/finance_store.dart';

class FinanceProvider extends ChangeNotifier {
  List<FinanceEntry> _entries = [];
  bool _loaded = false;
  double _dailyTarget = 0;

  FinanceProvider() {
    _init();
  }

  bool get loaded => _loaded;

  List<FinanceEntry> get entries => List.unmodifiable(_entries);

  double get dailyTarget => _dailyTarget;

  MonthSummary thisMonth() {
    final now = DateTime.now();
    return MonthSummary.of(_entries, now.year, now.month);
  }

  double todayIncome() => incomeOn(_entries, DateTime.now());

  Future<void> _init() async {
    _entries = await FinanceStore.load();
    _dailyTarget = await FinanceStore.loadTarget();
    _loaded = true;
    notifyListeners();
  }

  Future<void> setDailyTarget(double value) async {
    _dailyTarget = value < 0 ? 0 : value;
    await FinanceStore.saveTarget(_dailyTarget);
    notifyListeners();
  }

  Future<void> add({
    required bool isIncome,
    required double amount,
    required String category,
    String note = '',
    DateTime? date,
  }) async {
    if (amount <= 0) return;
    final entry = FinanceEntry(
      id: DateTime.now().microsecondsSinceEpoch,
      isIncome: isIncome,
      amount: amount,
      category: category.trim().isEmpty ? 'Other' : category.trim(),
      note: note.trim(),
      date: date ?? DateTime.now(),
    );
    _entries = [entry, ..._entries]..sort((a, b) => b.date.compareTo(a.date));
    await FinanceStore.save(_entries);
    notifyListeners();
  }

  Future<void> remove(int id) async {
    _entries = _entries.where((e) => e.id != id).toList();
    await FinanceStore.save(_entries);
    notifyListeners();
  }
}
