import 'package:flutter_test/flutter_test.dart';
import 'package:nex_alexander/services/tally.dart';

void main() {
  test('increment adds one', () {
    expect(Tally.increment(0), 1);
    expect(Tally.increment(41), 42);
  });

  test('increment stops at the maximum', () {
    expect(Tally.increment(Tally.max), Tally.max);
  });

  test('decrement takes one away', () {
    expect(Tally.decrement(5), 4);
  });

  test('decrement never goes below zero', () {
    expect(Tally.decrement(0), 0);
  });
}
