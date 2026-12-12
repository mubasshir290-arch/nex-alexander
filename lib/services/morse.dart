class Morse {
  static const _table = {
    'A': '.-',
    'B': '-...',
    'C': '-.-.',
    'D': '-..',
    'E': '.',
    'F': '..-.',
    'G': '--.',
    'H': '....',
    'I': '..',
    'J': '.---',
    'K': '-.-',
    'L': '.-..',
    'M': '--',
    'N': '-.',
    'O': '---',
    'P': '.--.',
    'Q': '--.-',
    'R': '.-.',
    'S': '...',
    'T': '-',
    'U': '..-',
    'V': '...-',
    'W': '.--',
    'X': '-..-',
    'Y': '-.--',
    'Z': '--..',
    '0': '-----',
    '1': '.----',
    '2': '..---',
    '3': '...--',
    '4': '....-',
    '5': '.....',
    '6': '-....',
    '7': '--...',
    '8': '---..',
    '9': '----.',
  };

  /// Letters are separated by a space, words by " / ".
  static String encode(String text) {
    final words = text.toUpperCase().trim().split(RegExp(r'\s+'));
    return words
        .map((w) => w
            .split('')
            .map((c) =>
                _table[c] ?? (throw FormatException('Cannot encode "$c"')))
            .join(' '))
        .join(' / ');
  }

  static String decode(String morse) {
    final trimmed = morse.trim();
    if (trimmed.isEmpty) return '';
    final reverse = {for (final e in _table.entries) e.value: e.key};
    final words = trimmed.split(RegExp(r'\s*/\s*'));
    return words
        .map((w) => w
            .trim()
            .split(RegExp(r'\s+'))
            .map((code) =>
                reverse[code] ??
                (throw FormatException('Unknown code "$code"')))
            .join())
        .join(' ');
  }
}
