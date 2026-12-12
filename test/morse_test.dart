import 'package:flutter_test/flutter_test.dart';
import 'package:nex_alexander/services/morse.dart';

void main() {
  test('encodes SOS', () {
    expect(Morse.encode('SOS'), '... --- ...');
  });

  test('separates words with a slash', () {
    expect(Morse.encode('Hi there'), '.... .. / - .... . .-. .');
  });

  test('decodes SOS', () {
    expect(Morse.decode('... --- ...'), 'SOS');
  });

  test('round trip keeps letters, digits and words', () {
    const text = 'HELLO WORLD 42';
    expect(Morse.decode(Morse.encode(text)), text);
  });

  test('a character with no Morse code is reported', () {
    expect(() => Morse.encode('hi!'), throwsFormatException);
  });

  test('an unknown Morse code is reported', () {
    expect(() => Morse.decode('......'), throwsFormatException);
  });
}
