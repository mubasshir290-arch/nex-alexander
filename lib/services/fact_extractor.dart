class ExtractedFact {
  final String key;
  final String value;
  const ExtractedFact(this.key, this.value);
}

/// Rule-based, fully on-device learning of simple personal facts from what
/// the user says. Nothing here touches the network.
class FactExtractor {
  static const _stop = {
    'and', 'but', 'or', 'so', 'because', 'i', 'then', 'also', 'though',
  };

  static final _rules = <_Rule>[
    _Rule('name', RegExp(r"\bmy name is ([A-Za-z][A-Za-z'\-]*(?: [A-Za-z][A-Za-z'\-]*){0,2})", caseSensitive: false)),
    _Rule('nickname', RegExp(r"\bcall me ([A-Za-z][A-Za-z'\-]*(?: [A-Za-z][A-Za-z'\-]*){0,1})", caseSensitive: false)),
    _Rule('location', RegExp(r"\bi (?:live|stay) in ([^.,!?\n]{2,40})", caseSensitive: false)),
    _Rule('hometown', RegExp(r"\bi(?:'m| am) from ([^.,!?\n]{2,40})", caseSensitive: false)),
    _Rule('birthday', RegExp(r"\bmy birthday is ([^.!?\n]{3,30})", caseSensitive: false)),
    _Rule('work', RegExp(r"\bi work (?:as|at|for|in) ([^.,!?\n]{2,40})", caseSensitive: false)),
    _Rule('likes', RegExp(r"\bi (?:like|love|enjoy) ([^.,!?\n]{2,60})", caseSensitive: false), multi: true),
    _Rule('dislikes', RegExp(r"\bi (?:hate|dislike|can't stand) ([^.,!?\n]{2,60})", caseSensitive: false), multi: true),
    _Rule('note', RegExp(r"\bremember (?:that )?([^.!?\n]{3,200})", caseSensitive: false), multi: true),
  ];

  static List<ExtractedFact> extract(String message) {
    final found = <ExtractedFact>[];
    for (final rule in _rules) {
      for (final m in rule.pattern.allMatches(message)) {
        final value = _clean(m.group(1) ?? '', cutAtStop: rule.key != 'note');
        if (value.length < 2) continue;
        final key = rule.multi ? '${rule.key}:${value.toLowerCase()}' : rule.key;
        found.add(ExtractedFact(key, value));
      }
    }
    return found;
  }

  static String _clean(String raw, {required bool cutAtStop}) {
    var words = raw.trim().split(RegExp(r'\s+'));
    if (cutAtStop) {
      final cut = words.indexWhere((w) => _stop.contains(w.toLowerCase()));
      // Keep at least the first word even if it is a stop word.
      if (cut > 0) words = words.sublist(0, cut);
    }
    return words.join(' ').replaceAll(RegExp(r'[\s.,!?;:]+$'), '');
  }

  /// Human label for a fact key, e.g. "likes:pizza" -> "Likes".
  static String label(String key) {
    final base = key.split(':').first;
    switch (base) {
      case 'name':
        return 'Name';
      case 'nickname':
        return 'Nickname';
      case 'location':
        return 'Lives in';
      case 'hometown':
        return 'From';
      case 'birthday':
        return 'Birthday';
      case 'work':
        return 'Work';
      case 'likes':
        return 'Likes';
      case 'dislikes':
        return 'Dislikes';
      case 'note':
        return 'Note';
      default:
        return 'Fact';
    }
  }
}

class _Rule {
  final String key;
  final RegExp pattern;
  final bool multi;
  _Rule(this.key, this.pattern, {this.multi = false});
}
