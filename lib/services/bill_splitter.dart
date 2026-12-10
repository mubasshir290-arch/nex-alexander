class BillSplitter {
  static List<double> splitEqually(double total, int people) {
    if (people <= 0) throw const FormatException('Need at least one person');
    if (total < 0) throw const FormatException('Total cannot be negative');

    final totalPaise = (total * 100).round();
    final base = totalPaise ~/ people;
    final remainder = totalPaise % people;

    return [
      for (var i = 0; i < people; i++)
        (base + (i < remainder ? 1 : 0)) / 100,
    ];
  }

  static List<String> parseNames(String raw) => raw
      .split(',')
      .map((s) => s.trim())
      .where((s) => s.isNotEmpty)
      .toList();
}
