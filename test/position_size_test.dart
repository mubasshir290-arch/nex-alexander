import 'package:flutter_test/flutter_test.dart';
import 'package:nex_alexander/services/position_size.dart';

void main() {
  test('long trade: risk divided by per-share risk', () {
    expect(
        PositionSize.shares(
            accountSize: 100000,
            riskPercent: 1,
            entryPrice: 500,
            stopPrice: 490),
        100);
  });

  test('short trade: stop above entry works the same way', () {
    expect(
        PositionSize.shares(
            accountSize: 100000,
            riskPercent: 1,
            entryPrice: 100,
            stopPrice: 104),
        250);
  });

  test('shares are rounded down, never up', () {
    expect(
        PositionSize.shares(
            accountSize: 10000,
            riskPercent: 1,
            entryPrice: 333,
            stopPrice: 300),
        3);
  });

  test('risk budget is the account times the risk percent', () {
    expect(PositionSize.riskAmount(100000, 2), 2000);
  });

  test('estimated loss uses the rounded share count at the stop price', () {
    expect(PositionSize.estimatedLoss(100, 500, 490), 1000);
    expect(PositionSize.estimatedLoss(3, 333, 300), 99);
  });

  test('estimated loss never exceeds the risk budget for the same inputs', () {
    final shares = PositionSize.shares(
        accountSize: 10000, riskPercent: 1, entryPrice: 333, stopPrice: 300);
    final loss = PositionSize.estimatedLoss(shares, 333, 300);
    expect(loss, lessThanOrEqualTo(PositionSize.riskAmount(10000, 1)));
  });

  test('position value is shares times entry price', () {
    expect(PositionSize.positionValue(10, 5), 50);
  });

  test('bad inputs are reported', () {
    expect(
        () => PositionSize.shares(
            accountSize: 0, riskPercent: 1, entryPrice: 10, stopPrice: 9),
        throwsFormatException);
    expect(
        () => PositionSize.shares(
            accountSize: 100, riskPercent: 0, entryPrice: 10, stopPrice: 9),
        throwsFormatException);
    expect(
        () => PositionSize.shares(
            accountSize: 100, riskPercent: 1, entryPrice: 10, stopPrice: 10),
        throwsFormatException);
  });

  test('infinite inputs are reported', () {
    expect(
        () => PositionSize.shares(
            accountSize: double.infinity,
            riskPercent: 1,
            entryPrice: 10,
            stopPrice: 9),
        throwsFormatException);
    expect(
        () => PositionSize.shares(
            accountSize: 100,
            riskPercent: 1,
            entryPrice: 10,
            stopPrice: double.infinity),
        throwsFormatException);
  });

  test('NaN inputs are reported', () {
    expect(
        () => PositionSize.shares(
            accountSize: 100,
            riskPercent: double.nan,
            entryPrice: 10,
            stopPrice: 9),
        throwsFormatException);
    expect(
        () => PositionSize.shares(
            accountSize: 100,
            riskPercent: 1,
            entryPrice: double.nan,
            stopPrice: 9),
        throwsFormatException);
  });

  test('non-finite values from intermediate steps are reported', () {
    expect(() => PositionSize.riskAmount(1e308, 100), throwsFormatException);
    expect(() => PositionSize.estimatedLoss(1000000000, 1e308, 1),
        throwsFormatException);
    expect(() => PositionSize.positionValue(1000000000, 1e308),
        throwsFormatException);
    expect(() => PositionSize.positionValue(10, double.infinity),
        throwsFormatException);
    expect(() => PositionSize.estimatedLoss(10, double.nan, 1),
        throwsFormatException);
  });

  test('a result above the share limit is reported', () {
    expect(
        () => PositionSize.shares(
            accountSize: 1e12, riskPercent: 100, entryPrice: 1, stopPrice: 0.5),
        throwsFormatException);
  });
}
