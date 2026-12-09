import 'package:flutter_test/flutter_test.dart';
import 'package:nex_alexander/services/pin_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('disabled by default', () async {
    expect(await PinService.isEnabled(), false);
  });

  test('correct PIN verifies, wrong PIN does not', () async {
    await PinService.setPin('1234');
    expect(await PinService.isEnabled(), true);
    expect(await PinService.verify('0000'), false);
    expect(await PinService.verify('1234'), true);
  });

  test('raw PIN is never stored', () async {
    await PinService.setPin('4821');
    final prefs = await SharedPreferences.getInstance();
    for (final key in prefs.getKeys()) {
      expect(prefs.get(key).toString().contains('4821'), false);
    }
  });

  test('lockout after too many wrong attempts', () async {
    await PinService.setPin('1234');
    for (var i = 0; i < PinService.maxAttempts; i++) {
      expect(await PinService.verify('9999'), false);
    }
    expect(await PinService.lockRemainingSeconds(), greaterThan(0));
    // Even the right PIN is refused while locked.
    expect(await PinService.verify('1234'), false);
  });

  test('clear removes the PIN', () async {
    await PinService.setPin('1234');
    await PinService.clear();
    expect(await PinService.isEnabled(), false);
  });
}
