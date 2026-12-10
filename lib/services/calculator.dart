class Calculator {
  static double evaluate(String input) {
    final parser = _Parser(input.replaceAll('×', '*').replaceAll('÷', '/').replaceAll(' ', ''));
    final value = parser.parseExpression();
    if (!parser.atEnd) {
      throw const FormatException('Unexpected character');
    }
    if (value.isNaN || value.isInfinite) {
      throw const FormatException('Result is not a number');
    }
    return value;
  }

  static String format(double v) {
    if (v == v.roundToDouble() && v.abs() < 1e15) return v.toStringAsFixed(0);
    return v
        .toStringAsFixed(8)
        .replaceFirst(RegExp(r'0+$'), '')
        .replaceFirst(RegExp(r'\.$'), '');
  }
}

class _Parser {
  final String _s;
  int _i = 0;

  _Parser(this._s);

  bool get atEnd => _i >= _s.length;

  String get _peek => atEnd ? '' : _s[_i];

  double parseExpression() {
    var value = _term();
    while (_peek == '+' || _peek == '-') {
      final op = _s[_i++];
      final rhs = _term();
      value = op == '+' ? value + rhs : value - rhs;
    }
    return value;
  }

  double _term() {
    var value = _factor();
    while (_peek == '*' || _peek == '/') {
      final op = _s[_i++];
      final rhs = _factor();
      if (op == '/' && rhs == 0) {
        throw const FormatException('Cannot divide by zero');
      }
      value = op == '*' ? value * rhs : value / rhs;
    }
    return value;
  }

  double _factor() {
    if (_peek == '-') {
      _i++;
      return -_factor();
    }
    if (_peek == '(') {
      _i++;
      final value = parseExpression();
      if (_peek != ')') throw const FormatException('Missing closing bracket');
      _i++;
      return value;
    }
    final start = _i;
    while (!atEnd && (RegExp(r'[0-9.]').hasMatch(_s[_i]))) {
      _i++;
    }
    if (start == _i) throw const FormatException('Expected a number');
    final value = double.tryParse(_s.substring(start, _i));
    if (value == null) throw const FormatException('Bad number');
    return value;
  }
}
