class LapTimer {
  static String format(Duration d) {
    final minutes = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    final hundredths =
        (d.inMilliseconds.remainder(1000) ~/ 10).toString().padLeft(2, '0');
    final core = '$minutes:$seconds.$hundredths';
    return d.inHours > 0 ? '${d.inHours}:$core' : core;
  }

  /// Laps are stored as running totals; this turns them into each lap's own time.
  static List<Duration> splits(List<Duration> totals) => [
        for (var i = 0; i < totals.length; i++)
          i == 0 ? totals[0] : totals[i] - totals[i - 1],
      ];
}
