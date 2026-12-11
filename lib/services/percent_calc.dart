class PercentCalc {
  static double percentOf(double percent, double value) => percent * value / 100;

  static double whatPercent(double part, double whole) {
    if (whole == 0) throw const FormatException('The whole cannot be zero');
    return part / whole * 100;
  }

  static double change(double from, double to) {
    if (from == 0) throw const FormatException('The starting value cannot be zero');
    return (to - from) / from * 100;
  }
}
