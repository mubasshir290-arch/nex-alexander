class Countdown {
  /// Whole calendar days from today to the target. Negative means it has passed.
  static int daysUntil(DateTime target, DateTime today) {
    final t = DateTime.utc(target.year, target.month, target.day);
    final n = DateTime.utc(today.year, today.month, today.day);
    return t.difference(n).inDays;
  }

  static String label(int days) {
    if (days == 0) return 'Today';
    if (days == 1) return 'Tomorrow';
    if (days == -1) return 'Yesterday';
    if (days > 0) return 'days to go';
    return 'days ago';
  }
}
