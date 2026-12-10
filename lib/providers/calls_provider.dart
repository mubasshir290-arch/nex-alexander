import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';
import '../services/allowed_callers.dart';
import '../services/call_answering.dart';
import '../services/call_screening.dart';
import 'memory_provider.dart';

class CallsProvider extends ChangeNotifier {
  static const greeting =
      'This is Nex, Mudhassir\'s assistant. Mudhassir will call you back shortly.';

  final MemoryProvider memory;
  StreamSubscription<IncomingCall>? _sub;
  bool _active = false;
  bool _canAnswer = false;
  List<String> _allowed = [];
  final FlutterTts _tts = FlutterTts();
  bool _busy = false;

  CallsProvider({required this.memory}) {
    _init();
  }

  bool get active => _active;
  bool get canAnswer => _canAnswer;
  List<String> get allowed => List.unmodifiable(_allowed);

  Future<void> _init() async {
    _active = await CallScreening.isActive();
    _canAnswer = await CallAnswering.hasPermission();
    _allowed = await AllowedCallers.load();
    _sub = CallScreening.incoming().listen(
      _onIncoming,
      onError: (_) {},
    );
    notifyListeners();
  }

  Future<void> _onIncoming(IncomingCall call) async {
    memory.recordCall('Incoming call from ${call.number}');
    if (!await AllowedCallers.isAllowed(call.number)) return;
    if (!_canAnswer || _busy) return;
    _busy = true;
    try {
      await _answerAndGreet(call);
    } finally {
      _busy = false;
    }
  }

  Future<void> _answerAndGreet(IncomingCall call) async {
    var answered = false;
    for (var i = 0; i < 6 && !answered; i++) {
      answered = await CallAnswering.answer();
      if (!answered) await Future<void>.delayed(const Duration(milliseconds: 500));
    }
    if (!answered) {
      await memory.recordCall('Allowed call from ${call.number} could not be answered');
      return;
    }

    await Future<void>.delayed(const Duration(seconds: 2));
    await CallAnswering.setSpeaker(true);
    try {
      await _tts.setLanguage('en-IN');
      await _tts.awaitSpeakCompletion(true);
      await _tts.speak(greeting);
    } catch (_) {}
    await CallAnswering.endCall();
    await CallAnswering.setSpeaker(false);
    await memory.recordCall(
        'Answered call from ${call.number}, played the greeting and hung up');
  }

  Future<bool> enable() async {
    _active = await CallScreening.requestRole();
    notifyListeners();
    return _active;
  }

  Future<bool> enableAnswering() async {
    _canAnswer = await CallAnswering.requestPermission();
    notifyListeners();
    return _canAnswer;
  }

  Future<void> allow(String number) async {
    _allowed = await AllowedCallers.add(number);
    notifyListeners();
  }

  Future<void> disallow(String number) async {
    _allowed = await AllowedCallers.remove(number);
    notifyListeners();
  }

  Future<void> addNote(String note) async {
    final text = note.trim();
    if (text.isEmpty) return;
    await memory.recordCall('Note on a call: $text');
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
