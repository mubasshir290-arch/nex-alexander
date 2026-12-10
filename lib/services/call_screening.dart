import 'package:flutter/services.dart';

/// One incoming call, as reported by Android's call-screening service.
class IncomingCall {
  final String number;
  final DateTime time;
  const IncomingCall(this.number, this.time);
}

/// Thin bridge to the native call-screening code. Nex only observes calls:
/// it never answers, rejects or silences them.
class CallScreening {
  static const _method = MethodChannel('nex/calls');
  static const _events = EventChannel('nex/calls/events');

  /// True when Nex currently holds the call-screening role.
  static Future<bool> isActive() async {
    try {
      return (await _method.invokeMethod<bool>('isScreeningActive')) ?? false;
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return false;
    }
  }

  /// Opens the system prompt to let Nex screen calls. Resolves to whether
  /// the role was granted.
  static Future<bool> requestRole() async {
    try {
      return (await _method.invokeMethod<bool>('requestScreening')) ?? false;
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return false;
    }
  }

  static Future<String> readLog() async {
    try {
      return (await _method.invokeMethod<String>('readCallLog')) ?? '';
    } on PlatformException {
      return '';
    } on MissingPluginException {
      return '';
    }
  }

  static Future<void> clearLog() async {
    try {
      await _method.invokeMethod('clearCallLog');
    } on PlatformException {
    } on MissingPluginException {}
  }

  static Stream<IncomingCall> incoming() {
    return _events.receiveBroadcastStream().map((event) {
      final m = Map<String, dynamic>.from(event as Map);
      return IncomingCall(
        m['number'] as String,
        DateTime.fromMillisecondsSinceEpoch(m['time'] as int),
      );
    });
  }
}
