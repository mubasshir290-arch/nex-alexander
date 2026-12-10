import 'package:flutter_test/flutter_test.dart';
import 'package:nex_alexander/services/finance_store.dart';

FinanceEntry _e(int id, bool income, double amount, String cat, DateTime d) =>
    FinanceEntry(
      id: id,
      isIncome: income,
      amount: amount,
      category: cat,
      note: '',
      date: d,
    );

void main() {
  test('month summary adds income and expenses and computes profit', () {
    final entries = [
      _e(1, true, 5000, 'Sales', DateTime(2026, 12, 3)),
      _e(2, false, 1200, 'Ads', DateTime(2026, 12, 4)),
      _e(3, false, 300, 'Ads', DateTime(2026, 12, 9)),
      _e(4, false, 800, 'Shipping', DateTime(2026, 12, 9)),
    ];
    final s = MonthSummary.of(entries, 2026, 12);
    expect(s.income, 5000);
    expect(s.expenses, 2300);
    expect(s.profit, 2700);
    expect(s.expenseByCategory['Ads'], 1500);
    expect(s.expenseByCategory['Shipping'], 800);
  });

  test('entries from other months are left out', () {
    final entries = [
      _e(1, true, 999, 'Sales', DateTime(2026, 11, 30)),
      _e(2, false, 50, 'Ads', DateTime(2027, 1, 1)),
    ];
    final s = MonthSummary.of(entries, 2026, 12);
    expect(s.income, 0);
    expect(s.expenses, 0);
    expect(s.profit, 0);
  });

  test('entries survive a JSON round trip', () {
    final original = _e(7, false, 42.5, 'Tools', DateTime(2026, 12, 10, 9, 30));
    final back = FinanceEntry.fromJson(
        Map<String, dynamic>.from(original.toJson()));
    expect(back.id, 7);
    expect(back.isIncome, false);
    expect(back.amount, 42.5);
    expect(back.category, 'Tools');
    expect(back.date, DateTime(2026, 12, 10, 9, 30));
  });
  test('income on a day counts only income on that day', () {
    final day = DateTime(2026, 12, 10);
    final entries = [
      _e(1, true, 1000, 'Sales', DateTime(2026, 12, 10, 8)),
      _e(2, true, 500, 'Sales', DateTime(2026, 12, 10, 21)),
      _e(3, false, 300, 'Ads', DateTime(2026, 12, 10, 12)),
      _e(4, true, 900, 'Sales', DateTime(2026, 12, 9, 23)),
    ];
    expect(incomeOn(entries, day), 1500);
  });
}
