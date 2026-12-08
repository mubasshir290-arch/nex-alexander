import 'dart:convert';
import 'package:http/http.dart' as http;

class GroqService {
  static const String _apiKey = String.fromEnvironment('GROQ_API_KEY');
  static const String _model = 'llama-3.3-70b-versatile';
  static const String _baseUrl = 'https://api.groq.com/openai/v1/chat/completions';

  static const String _systemPrompt = '''
You are Nex, an autonomous AI assistant. You are precise, helpful, and efficient.
You speak in clear, direct language. You never refuse reasonable requests.
Keep responses concise unless asked for detail.
''';

  static Future<String> chat(String userMessage) async {
    if (_apiKey.isEmpty) {
      return 'API key not configured. Set GROQ_API_KEY via --dart-define.';
    }

    final response = await http.post(
      Uri.parse(_baseUrl),
      headers: {
        'Authorization': 'Bearer $_apiKey',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'model': _model,
        'messages': [
          {'role': 'system', 'content': _systemPrompt},
          {'role': 'user', 'content': userMessage},
        ],
        'max_tokens': 1024,
        'temperature': 0.7,
      }),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      return (data['choices'] as List<dynamic>)[0]['message']['content'] as String;
    } else {
      throw Exception('Groq API error ${response.statusCode}: ${response.body}');
    }
  }
}