import 'dart:async';
import 'package:flutter/foundation.dart';
import '../services/call_screening.dart';
import 'memory_provider.dart';

/// Keeps the call-screening subscription alive and writes each incoming
/// call into permanent memory. Calls are never answered or blocked here.
class CallsProvider extends ChangeNotifier {
  final MemoryProvider memory;
  StreamSubscription<IncomingCall>? _sub;
  bool _active = false;

  CallsProvider({required this.memory}) {
    _init();
  }

  bool get active => _active;

  Future<void> _init() async {
    _active = await CallScreening.isActive();
    _sub = CallScreening.incoming().listen(
      (call) {
        memory.recordCall('Incoming call from ${call.number}');
      },
      onError: (_) {},
    );
    notifyListeners();
  }

  /// Asks Android for the call-screening role. Only the user can grant it.
  Future<bool> enable() async {
    _active = await CallScreening.requestRole();
    notifyListeners();
    return _active;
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
