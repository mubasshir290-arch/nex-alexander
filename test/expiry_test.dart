import 'package:flutter_test/flutter_test.dart';
import 'package:nex_alexander/services/expiry_store.dart';

void main() {
  test('expiry later the same month counts the days', () {
    expect(daysLeft(DateTime(2026, 12, 15), DateTime(2026, 12, 10)), 5);
  });

  test('expiry today counts as zero', () {
    expect(daysLeft(DateTime(2026, 12, 10, 18), DateTime(2026, 12, 10, 8)), 0);
  });

  test('a passed expiry is negative', () {
    expect(daysLeft(DateTime(2026, 12, 1), DateTime(2026, 12, 10)), -9);
  });

  test('item survives a JSON round trip', () {
    final original = ExpiryItem(id: 4, name: 'Laptop warranty', expiresOn: DateTime(2027, 3, 1));
    final back = ExpiryItem.fromJson(Map<String, dynamic>.from(original.toJson()));
    expect(back.name, 'Laptop warranty');
    expect(back.expiresOn, DateTime(2027, 3, 1));
  });
}
