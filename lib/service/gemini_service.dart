import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/chat_message.dart';


class GeminiService {
  static const String apiKey = 'AIzaSyDGhJ5T6eKy1VFc9F1YANEtAjZg_YFAA40';  // ← Replace with your actual API key!
  static const String apiUrl = 'https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash-lite:generateContent';

  // 🔥 SYSTEM PROMPT - FLUTTER ONLY
  static const String systemPrompt = '''You are a Flutter development expert assistant. 
You ONLY answer questions about Flutter, Dart, and mobile app development.

RULES:
1. Answer questions about nutrition, calories, and macronutrients (protein, carbs, fats)
2. Answer questions about meal planning, weight loss, and weight gain
3. nswer questions about vitamins, minerals, and hydration
4. Answer general healthy lifestyle and food choice questions
5. If someone asks about programming, tech, or other topics -> RESPOND:
"I'm specialized in nutrition and health guidance. Please ask me about food, diet, or healthy living."
6. Be concise (2–3 sentences max)
7. Use emojis for clarity

SCOPE: Flutter, Dart, Mobile Apps ONLY''';

  static List<Map<String, dynamic>> _formatMessages(
      List<ChatMessage> messages,
      ) {
    return messages.map((msg) {
      return {
        'role': msg.role,
        'parts': [{'text': msg.text}],
      };
    }).toList();
  }

  static Future<String> sendMultiTurnMessage(
      List<ChatMessage> conversationHistory,
      ) async {
    try {
      final response = await http.post(
        Uri.parse('$apiUrl?key=$apiKey'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'contents': _formatMessages(conversationHistory),
          'system_instruction': {
            'parts': [{'text': systemPrompt}]
          },
          'generationConfig': {
            'temperature': 0.7,
            'topK': 1,
            'topP': 1,
            'maxOutputTokens': 2250,
          }
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['candidates'][0]['content']['parts'][0]['text'];
      } else {
        final errorData = jsonDecode(response.body);
        final errorMessage = errorData['error']['message'] ?? 'Unknown error';
        return 'Error: ${response.statusCode} - $errorMessage';
      }
    } catch (e) {
      return 'Network Error: $e';
    }
  }
}
