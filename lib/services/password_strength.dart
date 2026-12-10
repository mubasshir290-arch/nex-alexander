import 'dart:math' as math;

/// Offline password strength check. Pure logic: nothing is stored or sent.
enum StrengthLevel { veryWeak, weak, fair, strong, veryStrong }

class StrengthResult {
  final StrengthLevel level;
  final double estimatedBits;
  final List<String> tips;

  const StrengthResult(this.level, this.estimatedBits, this.tips);
}

class PasswordStrength {
  static const _common = {
    'password', '123456', '12345678', 'qwerty', 'abc123', 'letmein',
    'welcome', 'admin', 'iloveyou', 'monkey', 'dragon', '111111',
  };

  static StrengthResult check(String password) {
    if (password.isEmpty) {
      return const StrengthResult(
          StrengthLevel.veryWeak, 0, ['Type a password to check it']);
    }

    final tips = <String>[];
    var pool = 0;
    if (RegExp(r'[a-z]').hasMatch(password)) pool += 26;
    if (RegExp(r'[A-Z]').hasMatch(password)) pool += 26;
    if (RegExp(r'[0-9]').hasMatch(password)) pool += 10;
    if (RegExp(r'[^a-zA-Z0-9]').hasMatch(password)) pool += 32;

    var bits = password.length * math.log(pool) / math.ln2;

    if (_common.contains(password.toLowerCase())) {
      bits = 0;
      tips.add('This is a very common password');
    }
    if (RegExp(r'(.)\1{2,}').hasMatch(password)) {
      bits *= 0.6;
      tips.add('Avoid repeating the same character three or more times');
    }
    if (password.length < 12) tips.add('Use at least 12 characters');
    if (pool < 62) tips.add('Mix upper and lower case, numbers and symbols');

    final level = bits < 28
        ? StrengthLevel.veryWeak
        : bits < 36
            ? StrengthLevel.weak
            : bits < 60
                ? StrengthLevel.fair
                : bits < 80
                    ? StrengthLevel.strong
                    : StrengthLevel.veryStrong;

    return StrengthResult(level, bits, tips);
  }

  static String label(StrengthLevel l) {
    switch (l) {
      case StrengthLevel.veryWeak:
        return 'Very weak';
      case StrengthLevel.weak:
        return 'Weak';
      case StrengthLevel.fair:
        return 'Fair';
      case StrengthLevel.strong:
        return 'Strong';
      case StrengthLevel.veryStrong:
        return 'Very strong';
    }
  }
}
