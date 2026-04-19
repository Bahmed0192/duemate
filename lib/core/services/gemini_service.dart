import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';

class GeminiService {
  Future<String> generateReminderMessage({
    required String clientName,
    required double amountDue,
    required int daysOverdue,
    required int followUpCount,
    required String tone,
    required String channel,
  }) async {
    final apiKey = dotenv.env['GEMINI_API_KEY'];
    if (apiKey == null || apiKey.isEmpty) {
      throw Exception('Gemini API key is not configured.');
    }

    final url = Uri.parse('https://generativelanguage.googleapis.com/v1beta/models/gemini-1.5-flash:generateContent?key=$apiKey');
    
    final prompt = '''
You are a collections assistant for a business. Write a short payment reminder message to $clientName.
They owe $amountDue. The payment is $daysOverdue days overdue.
This is follow-up number ${followUpCount + 1}.
Tone: $tone.
Channel to be sent: $channel.
Keep the message concise (max 200 tokens). Do not include placeholders, use the details provided.
''';

    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        "contents": [{
          "parts": [{"text": prompt}]
        }]
      }),
    );

    if (response.statusCode == 200) {
      final jsonResponse = jsonDecode(response.body);
      final text = jsonResponse['candidates'][0]['content']['parts'][0]['text'];
      return text.trim();
    } else {
      throw Exception('Failed to generate message: \${response.body}');
    }
  }
}
