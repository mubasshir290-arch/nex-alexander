class TextStats {
  static int words(String text) {
    final t = text.trim();
    return t.isEmpty ? 0 : t.split(RegExp(r'\s+')).length;
  }

  static int characters(String text) => text.length;

  static int charactersNoSpaces(String text) => text.replaceAll(RegExp(r'\s'), '').length;

  static int sentences(String text) => text
      .split(RegExp(r'[.!?]+'))
      .where((s) => s.trim().isNotEmpty)
      .length;

  static Duration readingTime(String text, {int wordsPerMinute = 200}) {
    if (wordsPerMinute <= 0) throw const FormatException('Reading speed must be more than zero');
    final seconds = words(text) / wordsPerMinute * 60;
    return Duration(seconds: seconds.round());
  }

  static String formatReadingTime(Duration d) {
    if (d.inSeconds < 60) return '${d.inSeconds} sec';
    return '${d.inMinutes} min';
  }
}
