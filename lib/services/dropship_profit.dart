class DropshipResult {
  final double platformFee;
  final double totalCost;
  final double profit;
  final double marginPercent;
  final double breakEvenPrice;

  const DropshipResult({
    required this.platformFee,
    required this.totalCost,
    required this.profit,
    required this.marginPercent,
    required this.breakEvenPrice,
  });
}

class DropshipProfit {
  static DropshipResult calculate({
    required double sellPrice,
    required double productCost,
    required double shippingCost,
    required double platformFeePercent,
    double otherCost = 0,
  }) {
    if (sellPrice <= 0) throw const FormatException('Selling price must be more than zero');
    if (productCost < 0 || shippingCost < 0 || otherCost < 0) {
      throw const FormatException('Costs cannot be negative');
    }
    if (platformFeePercent < 0 || platformFeePercent >= 100) {
      throw const FormatException('Platform fee must be from 0 to under 100');
    }

    final fee = sellPrice * platformFeePercent / 100;
    final costsBeforeFee = productCost + shippingCost + otherCost;
    final totalCost = costsBeforeFee + fee;
    final profit = sellPrice - totalCost;
    final margin = profit / sellPrice * 100;
    final breakEven = costsBeforeFee / (1 - platformFeePercent / 100);

    return DropshipResult(
      platformFee: fee,
      totalCost: totalCost,
      profit: profit,
      marginPercent: margin,
      breakEvenPrice: breakEven,
    );
  }
}
