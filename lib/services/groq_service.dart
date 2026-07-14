// lib/services/groq_service.dart
// Get your free API key at: https://console.groq.com
// lib/services/groq_service.dart
// Get your free API key at: https://console.groq.com
import 'dart:convert';
import 'package:http/http.dart' as http;

class GroqService {
  // ✅ Secured: This reads the key at compilation time instead of hardcoding it.
  static const String _apiKey = String.fromEnvironment('GROQ_API_KEY', defaultValue: 'YOUR_GROQ_API_KEY_HERE');
  static const String _endpoint =
      'https://api.groq.com/openai/v1/chat/completions';
  static const String _model = 'llama-3.1-8b-instant';

  static const String _system = '''
You are FloraBot, an expert AI assistant specializing in:
• Medicinal plants: Aloe Vera, Amla, Ashwagandha, Tulasi, Neem, Hibiscus, Castor, Honge, Mango, Papaya, Raktachandini, Amruta Balli, Doddapatre
• Plant diseases: identification, symptoms, treatment, prevention across crops like tomato, potato, apple, grape, corn, strawberry, peach, pepper, cherry, orange
• Herbal remedies, safe consumption guidelines, scientific names
• Agricultural best practices and crop disease management

Rules:
- Always be concise, accurate and helpful
- Use emojis naturally to make responses friendly
- Focus ONLY on plant-related topics
- If asked non-plant questions, politely redirect
- For medical/agricultural decisions, always advise consulting a professional
''';

  static Future<String> chat(
      List<Map<String, String>> conversationHistory) async {
    if (_apiKey == 'YOUR_GROQ_API_KEY_HERE') {
      return '🔑 FloraBot needs a Groq API key to work.\n\nRun your app using:\nflutter run --dart-define=GROQ_API_KEY=your_key';
    }

    try {
      final messages = [
        {'role': 'system', 'content': _system},
        ...conversationHistory,
      ];

      final response = await http
          .post(
        Uri.parse(_endpoint),
        headers: {
          'Authorization': 'Bearer $_apiKey',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'model': _model,
          'messages': messages,
          'max_tokens': 600,
          'temperature': 0.7,
        }),
      )
          .timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        final content =
            data['choices']?[0]?['message']?['content'] as String? ?? '';
        return content.trim().isEmpty
            ? '🌿 I could not generate a response. Please try again.'
            : content;
      } else if (response.statusCode == 401) {
        return '🔑 Invalid API key. Please check your Groq API key passed to --dart-define.';
      } else if (response.statusCode == 429) {
        return '⏳ Rate limit reached. Please wait a moment and try again.';
      } else {
        return '⚠️ FloraBot is temporarily unavailable (Error ${response.statusCode}).';
      }
    } on Exception catch (e) {
      if (e.toString().contains('TimeoutException')) {
        return '⏱️ Request timed out. Please check your internet connection.';
      }
      return '🌐 Network error. Please check your internet connection.';
    }
  }
}