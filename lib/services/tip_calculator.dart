class TipCalculator {
  static double tipAmount(double bill, double percent) {
    if (bill < 0) throw const FormatException('Bill cannot be negative');
    if (percent < 0) throw const FormatException('Tip cannot be negative');
    return (bill * percent / 100 * 100).round() / 100;
  }

  static double totalWithTip(double bill, double percent) {
    final billPaise = (bill * 100).round();
    final tipPaise = (tipAmount(bill, percent) * 100).round();
    return (billPaise + tipPaise) / 100;
  }
}
