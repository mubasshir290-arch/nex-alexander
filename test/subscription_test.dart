import 'package:flutter_test/flutter_test.dart';
import 'package:nex_alexander/services/subscription_store.dart';

void main() {
  test('renewal later this month counts the days', () {
    expect(daysUntilRenewal(15, DateTime(2026, 12, 10)), 5);
  });

  test('renewal today counts as zero', () {
    expect(daysUntilRenewal(10, DateTime(2026, 12, 10)), 0);
  });

  test('renewal already passed rolls over into next month', () {
    expect(daysUntilRenewal(5, DateTime(2026, 12, 10)), 26);
  });

  test('day 31 falls on the last day of a short month', () {
    expect(daysUntilRenewal(31, DateTime(2027, 2, 1)), 27);
  });

  test('subscription survives a JSON round trip', () {
    const original = Subscription(id: 3, name: 'Netflix', amount: 199, renewalDay: 12);
    final back = Subscription.fromJson(
        Map<String, dynamic>.from(original.toJson()));
    expect(back.name, 'Netflix');
    expect(back.amount, 199);
    expect(back.renewalDay, 12);
  });
}
