class RestTimer {
  static const presets = [30, 60, 90, 120, 180];

  static String format(int seconds) {
    if (seconds < 0) throw const FormatException('Seconds cannot be negative');
    final minutes = seconds ~/ 60;
    final secs = seconds % 60;
    return '$minutes:${secs.toString().padLeft(2, '0')}';
  }

  static int tick(int remaining) => remaining <= 0 ? 0 : remaining - 1;

  static bool isDone(int remaining) => remaining <= 0;
}
