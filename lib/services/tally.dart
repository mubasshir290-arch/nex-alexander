class Tally {
  static const max = 999999;

  static int increment(int value) => value >= max ? max : value + 1;

  static int decrement(int value) => value <= 0 ? 0 : value - 1;
}
