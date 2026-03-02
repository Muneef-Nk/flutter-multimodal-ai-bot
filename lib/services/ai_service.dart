import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart'; // Add this
import 'package:speech_to_text/speech_to_text.dart';
import 'package:flutter_tts/flutter_tts.dart';

class AIService {
  final SpeechToText speech = SpeechToText();
  final FlutterTts tts = FlutterTts();

  // Fetch key from .env file
  final String _apiKey = dotenv.env['OPENROUTER_API_KEY'] ?? "";

  Future<void> init() async {
    await speech.initialize();
    await tts.setLanguage("en-IN");
    await tts.setSpeechRate(0.5);
  }

  Future<String> getAIResponse(String prompt) async {
    if (_apiKey.isEmpty) return "Error: API Key missing";

    try {
      final response = await http.post(
        Uri.parse("https://openrouter.ai/api/v1/chat/completions"),
        headers: {"Authorization": "Bearer $_apiKey", "Content-Type": "application/json"},
        body: jsonEncode({
          "model": "google/gemma-2-9b-it",
          "messages": [
            {"role": "user", "content": prompt},
          ],
        }),
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body)["choices"][0]["message"]["content"].trim();
      }
    } catch (_) {}
    return "Error: Check connection.";
  }
}
