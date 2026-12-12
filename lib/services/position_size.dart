class PositionSize {
  static const maxShares = 1000000000;

  static double _requireFinite(String name, double value) {
    if (!value.isFinite) throw FormatException('$name must be a finite number');
    return value;
  }

  /// Risk budget from the inputs: account size times risk percent.
  static double riskAmount(double accountSize, double riskPercent) {
    _requireFinite('Account size', accountSize);
    _requireFinite('Risk', riskPercent);
    final amount = accountSize * riskPercent / 100;
    if (!amount.isFinite) {
      throw const FormatException('Risk budget is too large to calculate');
    }
    return amount;
  }

  /// Estimated loss if the entered stop price is hit, using the rounded share count.
  static double estimatedLoss(int shares, double entryPrice, double stopPrice) {
    _requireFinite('Entry price', entryPrice);
    _requireFinite('Stop price', stopPrice);
    final loss = shares * (entryPrice - stopPrice).abs();
    if (!loss.isFinite) {
      throw const FormatException('Estimated loss is too large to calculate');
    }
    return loss;
  }

  static double positionValue(int shares, double entryPrice) {
    _requireFinite('Entry price', entryPrice);
    final value = shares * entryPrice;
    if (!value.isFinite) {
      throw const FormatException('Position value is too large to calculate');
    }
    return value;
  }

  /// Estimate of whole shares for the entered stop price. Works for long
  /// (stop below entry) and short (stop above entry). Rounded down.
  static int shares({
    required double accountSize,
    required double riskPercent,
    required double entryPrice,
    required double stopPrice,
  }) {
    _requireFinite('Account size', accountSize);
    _requireFinite('Risk', riskPercent);
    _requireFinite('Entry price', entryPrice);
    _requireFinite('Stop price', stopPrice);

    if (accountSize <= 0) {
      throw const FormatException('Account size must be more than zero');
    }
    if (riskPercent <= 0 || riskPercent > 100) {
      throw const FormatException('Risk must be above 0 and up to 100');
    }
    if (entryPrice <= 0 || stopPrice <= 0) {
      throw const FormatException('Prices must be more than zero');
    }

    final perShareRisk = (entryPrice - stopPrice).abs();
    if (!perShareRisk.isFinite) {
      throw const FormatException('Prices are too large to calculate');
    }
    if (perShareRisk == 0) {
      throw const FormatException('Entry and stop cannot be the same');
    }

    final quotient = riskAmount(accountSize, riskPercent) / perShareRisk;
    if (!quotient.isFinite || quotient > maxShares) {
      throw const FormatException('Result is too large to calculate');
    }
    return quotient.floor();
  }
}
