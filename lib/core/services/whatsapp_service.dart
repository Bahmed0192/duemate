import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';

class WhatsAppService {
  Future<void> sendTextMessage({required String toPhone, required String messageBody}) async {
    final token = dotenv.env['META_WHATSAPP_API_TOKEN'];
    final phoneId = dotenv.env['META_WHATSAPP_PHONE_NUMBER_ID'];

    if (token == null || token.isEmpty || phoneId == null || phoneId.isEmpty) {
      throw Exception('WhatsApp API credentials are missing in .env');
    }

    // Clean phone number (Meta requires country code without '+')
    final cleanedPhone = toPhone.replaceAll(RegExp(r'\D'), '');

    final url = Uri.parse('https://graph.facebook.com/v25.0/$phoneId/messages');

    final payload = {
      "messaging_product": "whatsapp",
      "to": cleanedPhone,
      "type": "text",
      "text": {"body": messageBody}
    };

    final response = await http.post(
      url,
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
      body: jsonEncode(payload),
    );

    if (response.statusCode != 200) {
      // Decode Meta's error response structure if possible
      String errorDetails = 'Unknown error';
      try {
        final decoded = jsonDecode(response.body);
        if (decoded['error'] != null && decoded['error']['message'] != null) {
          errorDetails = decoded['error']['message'];
        } else {
          errorDetails = response.body; 
        }
      } catch (_) {
        errorDetails = response.body;
      }
      
      throw Exception('WhatsApp API Error: $errorDetails');
    }
  }
}
