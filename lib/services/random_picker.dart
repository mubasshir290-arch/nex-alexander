import 'dart:math';

class RandomPicker {
  static List<String> parseOptions(String raw) => raw
      .split(',')
      .map((s) => s.trim())
      .where((s) => s.isNotEmpty)
      .toList();

  static String pick(List<String> options, {Random? random}) {
    if (options.isEmpty) throw const FormatException('Add at least one option');
    final rng = random ?? Random();
    return options[rng.nextInt(options.length)];
  }
}
