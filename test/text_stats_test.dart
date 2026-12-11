import 'package:flutter_test/flutter_test.dart';
import 'package:nex_alexander/services/text_stats.dart';

void main() {
  test('words ignore extra spaces', () {
    expect(TextStats.words('  hello   world '), 2);
  });

  test('empty text has no words', () {
    expect(TextStats.words(''), 0);
    expect(TextStats.words('   '), 0);
  });

  test('characters without spaces skip all whitespace', () {
    expect(TextStats.charactersNoSpaces('a b\tc'), 3);
  });

  test('sentences end at full stop, question or exclamation mark', () {
    expect(TextStats.sentences('Hi. How are you? Fine!'), 3);
  });

  test('reading time is words divided by speed', () {
    final text = List.filled(400, 'word').join(' ');
    expect(TextStats.readingTime(text), const Duration(seconds: 120));
  });

  test('zero reading speed is reported', () {
    expect(() => TextStats.readingTime('hello', wordsPerMinute: 0), throwsFormatException);
  });

  test('reading time formats as seconds under a minute, minutes after', () {
    expect(TextStats.formatReadingTime(const Duration(seconds: 45)), '45 sec');
    expect(TextStats.formatReadingTime(const Duration(seconds: 150)), '2 min');
  });
}
