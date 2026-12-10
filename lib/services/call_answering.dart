import 'package:flutter/services.dart';

class CallAnswering {
  static const _method = MethodChannel('nex/calls');

  static Future<bool> _bool(String method, [Map<String, dynamic>? args]) async {
    try {
      return (await _method.invokeMethod<bool>(method, args)) ?? false;
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return false;
    }
  }

  static Future<bool> hasPermission() => _bool('hasAnswerPermission');

  static Future<bool> requestPermission() => _bool('requestAnswerPermission');

  static Future<bool> answer() => _bool('answerCall');

  static Future<bool> endCall() => _bool('endCall');

  static Future<bool> setSpeaker(bool on) => _bool('setSpeaker', {'on': on});
}
