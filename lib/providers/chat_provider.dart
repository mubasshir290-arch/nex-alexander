import 'package:flutter/material.dart';
import '../services/groq_service.dart';
import 'memory_provider.dart';

class ChatMessage {
  final String id;
  final String text;
  final bool isUser;
  final DateTime time;
  ChatMessage({required this.id, required this.text, required this.isUser, required this.time});
}

class ChatProvider extends ChangeNotifier {
  final MemoryProvider? memory;
  final List<ChatMessage> _msgs = [];
  bool _loading = false;

  ChatProvider({this.memory});

  List<ChatMessage> get messages => List.unmodifiable(_msgs);
  bool get loading => _loading;

  Future<void> send(String text) async {
    if (text.trim().isEmpty) return;
    _msgs.add(ChatMessage(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      text: text.trim(),
      isUser: true,
      time: DateTime.now(),
    ));
    _loading = true;
    notifyListeners();
    // Stored on this device only. Never added to what is sent to Groq.
    memory?.recordUser(text.trim());

    try {
      final reply = await GroqService.send(text.trim());
      if (reply != 'API key not configured.') memory?.recordNex(reply);
      _msgs.add(ChatMessage(
        id: '${DateTime.now().millisecondsSinceEpoch}_nex',
        text: reply,
        isUser: false,
        time: DateTime.now(),
      ));
    } catch (e) {
      _msgs.add(ChatMessage(
        id: '${DateTime.now().millisecondsSinceEpoch}_err',
        text: 'Something went wrong. Please try again.',
        isUser: false,
        time: DateTime.now(),
      ));
    }
    _loading = false;
    notifyListeners();
  }
}
