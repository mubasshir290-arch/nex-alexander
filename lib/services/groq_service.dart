import 'dart:convert';
import 'package:http/http.dart' as http;

class GroqService {
  static const _model = 'llama-3.3-70b-versatile';
  static const _url = 'https://api.groq.com/openai/v1/chat/completions';
  static const _system = 'You are Nex Alexander — an elite autonomous AI assistant. '
      'You are precise, intelligent, and loyal. Always address your owner as Sir. '
      'Be concise, helpful, and professional. You have no memory of previous conversations.';

  static Future<String> send(String message) async {
    final key = const String.fromEnvironment('GROQ_API_KEY');
    if (key.isEmpty) return 'API key not configured.';

    final response = await http.post(
      Uri.parse(_url),
      headers: {'Authorization': 'Bearer $key', 'Content-Type': 'application/json'},
      body: jsonEncode({
        'model': _model,
        'messages': [
          {'role': 'system', 'content': _system},
          {'role': 'user', 'content': message},
        ],
        'max_tokens': 1024,
        'temperature': 0.7,
      }),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['choices'][0]['message']['content'] as String;
    }
    throw Exception('Groq error ${response.statusCode}');
  }
}