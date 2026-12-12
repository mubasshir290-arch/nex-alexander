import 'package:flutter_test/flutter_test.dart';
import 'package:nex_alexander/services/dropship_profit.dart';

void main() {
  test('profit, fee and margin for a profitable order', () {
    final r = DropshipProfit.calculate(
      sellPrice: 1000,
      productCost: 400,
      shippingCost: 100,
      platformFeePercent: 10,
      otherCost: 50,
    );
    expect(r.platformFee, closeTo(100, 0.001));
    expect(r.totalCost, closeTo(650, 0.001));
    expect(r.profit, closeTo(350, 0.001));
    expect(r.marginPercent, closeTo(35, 0.001));
  });

  test('break-even price covers costs after the platform fee', () {
    final r = DropshipProfit.calculate(
      sellPrice: 1000,
      productCost: 400,
      shippingCost: 100,
      platformFeePercent: 10,
      otherCost: 50,
    );
    expect(r.breakEvenPrice, closeTo(611.11, 0.01));
  });

  test('a losing order has a negative profit', () {
    final r = DropshipProfit.calculate(
      sellPrice: 400,
      productCost: 400,
      shippingCost: 100,
      platformFeePercent: 0,
    );
    expect(r.profit, closeTo(-100, 0.001));
  });

  test('zero selling price is reported', () {
    expect(
        () => DropshipProfit.calculate(
            sellPrice: 0, productCost: 1, shippingCost: 0, platformFeePercent: 0),
        throwsFormatException);
  });

  test('negative costs are reported', () {
    expect(
        () => DropshipProfit.calculate(
            sellPrice: 100, productCost: -1, shippingCost: 0, platformFeePercent: 0),
        throwsFormatException);
  });

  test('a platform fee of 100% or more is reported', () {
    expect(
        () => DropshipProfit.calculate(
            sellPrice: 100, productCost: 1, shippingCost: 0, platformFeePercent: 100),
        throwsFormatException);
  });
}
