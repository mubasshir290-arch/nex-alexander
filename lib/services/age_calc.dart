class AgeCalc {
  static ({int years, int months, int days}) between(DateTime birth, DateTime today) {
    if (birth.isAfter(today)) throw const FormatException('Birth date is in the future');

    var totalMonths = (today.year - birth.year) * 12 + (today.month - birth.month);
    if (today.day < birth.day) totalMonths -= 1;

    final target = DateTime(birth.year, birth.month + totalMonths, 1);
    final lastDay = DateTime(target.year, target.month + 1, 0).day;
    final anchor = DateTime.utc(
        target.year, target.month, birth.day < lastDay ? birth.day : lastDay);
    final days = DateTime.utc(today.year, today.month, today.day)
        .difference(anchor)
        .inDays;

    return (years: totalMonths ~/ 12, months: totalMonths % 12, days: days);
  }
}
