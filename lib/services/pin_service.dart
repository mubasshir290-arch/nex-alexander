import 'dart:convert';
import 'dart:math';
import 'package:crypto/crypto.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Stores the app PIN as a salted SHA-256 hash (never the raw PIN) and
/// enforces escalating lockouts after repeated wrong attempts.
class PinService {
  static const pinLength = 4;
  static const maxAttempts = 5;

  static const _hashKey = 'pin_hash';
  static const _saltKey = 'pin_salt';
  static const _failKey = 'pin_failed';
  static const _tierKey = 'pin_tier';
  static const _lockUntilKey = 'pin_lock_until';
  static const _bioKey = 'pin_biometric';

  static String _hash(String pin, String salt) =>
      sha256.convert(utf8.encode('$salt:$pin')).toString();

  static String _newSalt() {
    final r = Random.secure();
    return base64Url.encode(List<int>.generate(16, (_) => r.nextInt(256)));
  }

  static Future<bool> isEnabled() async {
    final p = await SharedPreferences.getInstance();
    return p.getString(_hashKey) != null;
  }

  static Future<void> setPin(String pin) async {
    final p = await SharedPreferences.getInstance();
    final salt = _newSalt();
    await p.setString(_saltKey, salt);
    await p.setString(_hashKey, _hash(pin, salt));
    await p.remove(_failKey);
    await p.remove(_tierKey);
    await p.remove(_lockUntilKey);
  }

  static Future<void> clear() async {
    final p = await SharedPreferences.getInstance();
    for (final k in [
      _hashKey,
      _saltKey,
      _failKey,
      _tierKey,
      _lockUntilKey,
      _bioKey,
    ]) {
      await p.remove(k);
    }
  }

  /// Seconds left on the current lockout, or 0 if not locked.
  static Future<int> lockRemainingSeconds() async {
    final p = await SharedPreferences.getInstance();
    final until = p.getInt(_lockUntilKey) ?? 0;
    final left = until - DateTime.now().millisecondsSinceEpoch;
    return left <= 0 ? 0 : (left / 1000).ceil();
  }

  /// Returns true only if the PIN is correct and no lockout is active.
  static Future<bool> verify(String pin) async {
    final p = await SharedPreferences.getInstance();
    if (await lockRemainingSeconds() > 0) return false;

    final hash = p.getString(_hashKey);
    final salt = p.getString(_saltKey);
    if (hash == null || salt == null) return true;

    if (_hash(pin, salt) == hash) {
      await p.remove(_failKey);
      await p.remove(_tierKey);
      await p.remove(_lockUntilKey);
      return true;
    }

    final fails = (p.getInt(_failKey) ?? 0) + 1;
    if (fails >= maxAttempts) {
      final tier = p.getInt(_tierKey) ?? 0;
      final seconds = min(30 * (tier + 1), 600);
      await p.setInt(_tierKey, tier + 1);
      await p.setInt(_failKey, 0);
      await p.setInt(
        _lockUntilKey,
        DateTime.now().millisecondsSinceEpoch + seconds * 1000,
      );
    } else {
      await p.setInt(_failKey, fails);
    }
    return false;
  }

  static Future<bool> biometricEnabled() async {
    final p = await SharedPreferences.getInstance();
    return p.getBool(_bioKey) ?? false;
  }

  static Future<void> setBiometric(bool value) async {
    final p = await SharedPreferences.getInstance();
    await p.setBool(_bioKey, value);
  }
}
