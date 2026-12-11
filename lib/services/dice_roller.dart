import 'dart:math';

class DiceRoller {
  static List<int> roll({required int count, required int sides, Random? random}) {
    if (count < 1 || count > 10) throw const FormatException('Roll between 1 and 10 dice');
    if (sides < 2) throw const FormatException('A die needs at least 2 sides');
    final rng = random ?? Random();
    return [for (var i = 0; i < count; i++) rng.nextInt(sides) + 1];
  }

  static int total(List<int> rolls) => rolls.fold(0, (sum, r) => sum + r);
}
