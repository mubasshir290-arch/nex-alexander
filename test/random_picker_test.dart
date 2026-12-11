import 'dart:math';
import 'package:flutter_test/flutter_test.dart';
import 'package:nex_alexander/services/random_picker.dart';

void main() {
  test('picks one of the options', () {
    const options = ['Pizza', 'Dosa', 'Biryani'];
    expect(options, contains(RandomPicker.pick(options, random: Random(1))));
  });

  test('a single option is always picked', () {
    expect(RandomPicker.pick(['Tea'], random: Random(7)), 'Tea');
  });

  test('an empty list is reported', () {
    expect(() => RandomPicker.pick([]), throwsFormatException);
  });

  test('options are trimmed and empty entries dropped', () {
    expect(RandomPicker.parseOptions(' Pizza ,, Dosa , '), ['Pizza', 'Dosa']);
  });
}
