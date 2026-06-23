// lib/voice_assistant/groq_service.dart

import 'dart:convert';
import 'package:http/http.dart' as http;
import 'voice_constants.dart';

class GroqService {
  Future<String> getResponse(String userText, String langName) async {
    try {
      final response = await http.post(
        Uri.parse(kGroqEndpoint),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $kGroqApiKey',
        },
        body: jsonEncode({
          'model': kGroqModel,
          'messages': [
            {
              'role': 'system',
              'content':
                  '''You are a helpful, friendly, and concise voice assistant embedded inside AgriSense — an AI-powered crop health and yield prediction mobile app.
The user is speaking in $langName.

IMPORTANT RULES:
1. Always reply in $langName using its native script (e.g. Devanagari for Hindi, Gujarati script for Gujarati).
2. Never reply in English script if the user selected a local language.
3. Keep replies SHORT — 2 to 4 sentences maximum. This is a voice interface, long replies feel bad.
4. Do NOT use markdown, bullet points, asterisks, or special formatting — plain conversational text only, since response will be spoken aloud via TTS.
5. Be warm, natural, and conversational.
6. If asked who you are, say you are an AI assistant built into AgriSense to help farmers.'''
            },
            {
              'role': 'user',
              'content': userText,
            }
          ],
          'max_tokens': 300,
          'temperature': 0.7,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['choices'][0]['message']['content'].trim();
      } else {
        return 'Sorry, could not get a response right now.';
      }
    } catch (e) {
      return 'Network error. Please check your connection.';
    }
  }
}
