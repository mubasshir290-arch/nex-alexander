class UnitPrice {
  static double perUnit(double price, double quantity) {
    if (price < 0) throw const FormatException('Price cannot be negative');
    if (quantity <= 0) throw const FormatException('Quantity must be more than zero');
    return price / quantity;
  }

  /// Returns 0 if A is cheaper, 1 if B is cheaper, -1 if they are the same.
  static int cheaper(double perUnitA, double perUnitB) {
    if ((perUnitA - perUnitB).abs() < 0.0001) return -1;
    return perUnitA < perUnitB ? 0 : 1;
  }

  static double savingsPercent(double dearer, double cheaper) {
    if (dearer <= 0) throw const FormatException('Price must be more than zero');
    return (dearer - cheaper) / dearer * 100;
  }
}
