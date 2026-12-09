import 'package:flutter_test/flutter_test.dart';
import 'package:nex_alexander/providers/pomodoro_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('starts on a full focus session', () async {
    final p = PomodoroProvider();
    await p.loaded;
    expect(p.phase, PomodoroPhase.focus);
    expect(p.remainingSeconds, PomodoroProvider.focusSeconds);
    expect(p.label, '25:00');
    expect(p.running, false);
    p.dispose();
  });

  test('finished focus counts and moves to a short break', () async {
    final p = PomodoroProvider();
    await p.loaded;
    p.complete();
    expect(p.todayCount, 1);
    expect(p.phase, PomodoroPhase.shortBreak);
    expect(p.remainingSeconds, PomodoroProvider.shortSeconds);
    p.dispose();
  });

  test('fourth focus session leads to a long break', () async {
    final p = PomodoroProvider();
    await p.loaded;
    for (var i = 0; i < 3; i++) {
      p.complete(); // focus -> short break
      p.complete(); // short break -> focus
    }
    p.complete(); // 4th focus
    expect(p.todayCount, 4);
    expect(p.phase, PomodoroPhase.longBreak);
    p.dispose();
  });

  test('skip does not count a session', () async {
    final p = PomodoroProvider();
    await p.loaded;
    p.skip();
    expect(p.todayCount, 0);
    expect(p.phase, PomodoroPhase.shortBreak);
    p.dispose();
  });
}
