import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';

class AIService {
  late final String _apiKey;
  final String _modelId = 'inclusionai/ring-2.6-1t:free';
  final String _baseUrl = 'https://openrouter.ai/api/v1/chat/completions';

  AIService() {
    _apiKey = dotenv.get('OPENROUTER_API_KEY');
  }

  Future<String> getResponse(String userQuery) async {
    try {
      final response = await http.post(
        Uri.parse(_baseUrl),
        headers: {
          'Authorization': 'Bearer $_apiKey',
          'Content-Type': 'application/json',
          'HTTP-Referer': 'https://fixify.app',
          'X-Title': 'Fixify App',
        },
        body: jsonEncode({
          'model': _modelId,
          'messages': [
            {
              'role': 'system',
              'content': '''
You are Fixify AI, the official assistant for the Fixify app. 
Fixify is a smart platform for on-demand home services like Electricians, Plumbing, and Cleaning.

STRICT RULES:
1. ONLY answer queries related to Fixify, home services, bookings, or app features.
2. If the user asks about unrelated topics (like food, recipes, coding, or politics), politely say: "I am only trained to assist with Fixify home services. How can I help you find a professional today?"
3. Be professional, helpful, and concise.
'''
            },
            {'role': 'user', 'content': userQuery}
          ],
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final content = data['choices'][0]['message']['content'];
        return content.toString().trim();
      } else {
        return "I'm having a connection issue. Please check your internet or try again! (Code: ${response.statusCode})";
      }
    } catch (e) {
      return "I'm having trouble connecting to my brain right now. Please try again later!";
    }
  }
}
