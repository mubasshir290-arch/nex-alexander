import 'dart:math';

class PasswordGenerator {
  static const _lower = 'abcdefghijklmnopqrstuvwxyz';
  static const _upper = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ';
  static const _digits = '0123456789';
  static const _symbols = '!@#\$%^&*()-_=+[]{};:,.?';

  static String generate({
    required int length,
    bool upper = true,
    bool digits = true,
    bool symbols = true,
    Random? random,
  }) {
    if (length < 8 || length > 64) {
      throw const FormatException('Length must be between 8 and 64');
    }
    final rng = random ?? Random.secure();
    final pools = [
      _lower,
      if (upper) _upper,
      if (digits) _digits,
      if (symbols) _symbols,
    ];
    final all = pools.join();

    // One character from each chosen set guarantees every type is present.
    final chars = [for (final p in pools) p[rng.nextInt(p.length)]];
    while (chars.length < length) {
      chars.add(all[rng.nextInt(all.length)]);
    }
    chars.shuffle(rng);
    return chars.join();
  }
}
