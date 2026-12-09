import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/notification_service.dart';

enum PomodoroPhase { focus, shortBreak, longBreak }

class PomodoroProvider extends ChangeNotifier {
  static const focusSeconds = 25 * 60;
  static const shortSeconds = 5 * 60;
  static const longSeconds = 15 * 60;

  static int durationFor(PomodoroPhase p) {
    switch (p) {
      case PomodoroPhase.focus:
        return focusSeconds;
      case PomodoroPhase.shortBreak:
        return shortSeconds;
      case PomodoroPhase.longBreak:
        return longSeconds;
    }
  }

  PomodoroPhase _phase = PomodoroPhase.focus;
  int _remainingMs = focusSeconds * 1000;
  bool _running = false;
  DateTime? _endAt;
  Timer? _timer;
  int _todayCount = 0;

  late final Future<void> loaded;

  PomodoroProvider() {
    loaded = _load();
  }

  PomodoroPhase get phase => _phase;
  bool get running => _running;
  int get todayCount => _todayCount;
  int get remainingSeconds => (_remainingMs / 1000).ceil();

  double get progress {
    final total = durationFor(_phase) * 1000;
    final frac = _remainingMs / total;
    return (1 - frac).clamp(0.0, 1.0).toDouble();
  }

  String get label {
    final s = remainingSeconds;
    final m = (s ~/ 60).toString().padLeft(2, '0');
    final r = (s % 60).toString().padLeft(2, '0');
    return '$m:$r';
  }

  String _today() => DateTime.now().toIso8601String().substring(0, 10);

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getString('pomo_date') == _today()) {
      _todayCount = prefs.getInt('pomo_count') ?? 0;
      notifyListeners();
    }
  }

  Future<void> _saveCount() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('pomo_date', _today());
    await prefs.setInt('pomo_count', _todayCount);
  }

  void start() {
    if (_running) return;
    _endAt = DateTime.now().add(Duration(milliseconds: _remainingMs));
    _running = true;
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(milliseconds: 200), (_) => _tick());
    notifyListeners();
  }

  void pause() {
    _timer?.cancel();
    _running = false;
    _endAt = null;
    notifyListeners();
  }

  void toggle() => _running ? pause() : start();

  void reset() {
    _timer?.cancel();
    _running = false;
    _endAt = null;
    _remainingMs = durationFor(_phase) * 1000;
    notifyListeners();
  }

  void selectPhase(PomodoroPhase p) {
    _phase = p;
    reset();
  }

  /// Move to the next phase without counting a finished session.
  void skip() {
    _phase = _nextPhase();
    reset();
  }

  /// Called when the countdown reaches zero.
  void complete() {
    final wasFocus = _phase == PomodoroPhase.focus;
    if (wasFocus) {
      _todayCount++;
      _saveCount();
    }
    _buzz();
    _notify(
      wasFocus ? 'Focus session complete' : 'Break is over',
      wasFocus ? 'Time for a break.' : 'Ready for the next focus session?',
    );
    _phase = _nextPhase();
    reset();
  }

  PomodoroPhase _nextPhase() {
    if (_phase != PomodoroPhase.focus) return PomodoroPhase.focus;
    return (_todayCount > 0 && _todayCount % 4 == 0)
        ? PomodoroPhase.longBreak
        : PomodoroPhase.shortBreak;
  }

  void _tick() {
    final end = _endAt;
    if (end == null) return;
    final left = end.difference(DateTime.now()).inMilliseconds;
    if (left <= 0) {
      complete();
    } else {
      _remainingMs = left;
      notifyListeners();
    }
  }

  Future<void> _buzz() async {
    try {
      await HapticFeedback.heavyImpact();
    } catch (_) {}
  }

  Future<void> _notify(String title, String body) async {
    try {
      await NotificationService.show(title, body);
    } catch (_) {}
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
