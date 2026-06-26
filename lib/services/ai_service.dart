import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../data/health_data.dart';
import '../models/chat_message.dart';
import 'storage_service.dart';

class AiService {
  static const _openAiBase = 'https://api.openai.com/v1';
  static const _deepSeekBase = 'https://api.deepseek.com/v1';
  static const _chatModelOpenAi = 'gpt-4o-mini';
  static const _visionModel = 'gpt-4o';
  static const _deepSeekModel = 'deepseek-chat';

  static Future<String> sendMessage({
    required List<ChatMessage> history,
    required String userMessage,
    String? imageBase64,
  }) async {
    final provider = await StorageService.getProvider();
    final openAiKey = await StorageService.getOpenAiKey();
    final deepSeekKey = await StorageService.getDeepSeekKey();

    // Vision always uses OpenAI GPT-4o
    final useVision = imageBase64 != null;
    final useOpenAi = useVision || provider == 'openai';

    String? apiKey;
    String baseUrl;
    String model;

    if (useOpenAi) {
      if (openAiKey == null || openAiKey.isEmpty) {
        throw Exception('OpenAI API key not set. Please add it in Settings.');
      }
      apiKey = openAiKey;
      baseUrl = _openAiBase;
      model = useVision ? _visionModel : _chatModelOpenAi;
    } else {
      if (deepSeekKey == null || deepSeekKey.isEmpty) {
        throw Exception('DeepSeek API key not set. Please add it in Settings.');
      }
      apiKey = deepSeekKey;
      baseUrl = _deepSeekBase;
      model = _deepSeekModel;
    }

    final messages = <Map<String, dynamic>>[
      {'role': 'system', 'content': HealthData.fullSystemPrompt},
    ];

    // Add history (last 10 messages to save tokens)
    final recentHistory = history.length > 10 ? history.sublist(history.length - 10) : history;
    for (final msg in recentHistory) {
      if (msg.role != MessageRole.system) {
        messages.add({'role': msg.role.name, 'content': msg.content});
      }
    }

    // Add current user message
    if (useVision && imageBase64 != null) {
      messages.add({
        'role': 'user',
        'content': [
          {'type': 'text', 'text': userMessage},
          {
            'type': 'image_url',
            'image_url': {'url': 'data:image/jpeg;base64,$imageBase64'},
          },
        ],
      });
    } else {
      messages.add({'role': 'user', 'content': userMessage});
    }

    final response = await http.post(
      Uri.parse('$baseUrl/chat/completions'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $apiKey',
      },
      body: jsonEncode({
        'model': model,
        'messages': messages,
        'max_tokens': 1000,
        'temperature': 0.7,
      }),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['choices'][0]['message']['content'] as String;
    } else {
      final error = jsonDecode(response.body);
      throw Exception(error['error']?['message'] ?? 'API error: ${response.statusCode}');
    }
  }

  static Future<String> transcribeAudio(String filePath) async {
    final openAiKey = await StorageService.getOpenAiKey();
    if (openAiKey == null || openAiKey.isEmpty) {
      throw Exception('OpenAI API key required for voice transcription.');
    }

    final file = File(filePath);
    if (!await file.exists()) throw Exception('Audio file not found.');

    final request = http.MultipartRequest(
      'POST',
      Uri.parse('$_openAiBase/audio/transcriptions'),
    );
    request.headers['Authorization'] = 'Bearer $openAiKey';
    request.fields['model'] = 'whisper-1';
    request.fields['language'] = 'en';
    request.files.add(await http.MultipartFile.fromPath('file', filePath));

    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['text'] as String;
    } else {
      throw Exception('Transcription failed: ${response.statusCode}');
    }
  }

  static Future<String> analyzeFoodImage(String imageBase64) async {
    const prompt = '''
Analyze this food image for Dipesh Dodani (40yr male, India).

His health concerns:
- HbA1c 5.9% (prediabetes) — avoid high sugar/high GI foods
- Cholesterol 255.8 mg/dl — avoid saturated fat, fried food, maida
- Triglycerides 251.1 mg/dl — avoid refined carbs, excess sugar
- CRP 17.3 mg/L (inflammation) — avoid processed foods, trans fats
- Uric Acid 7.8 mg/dl (HIGH) — avoid red meat (not applicable, he's veg), beer, fructose
- SGPT liver 50.8 (slightly high) — avoid fried food, alcohol
- Hemoglobin 12.1 (low) — needs iron-rich foods
- Pure vegetarian

Please respond with:
1. 🍽️ What food this appears to be
2. 🟢 GOOD / 🟡 EAT CAREFULLY / 🔴 AVOID verdict
3. Why (2-3 specific points referencing his exact health numbers)
4. If AVOID or CAREFUL: suggest a better alternative
5. Portion advice if applicable

Keep it friendly and actionable. Use simple language.
''';
    return sendMessage(
      history: [],
      userMessage: prompt,
      imageBase64: imageBase64,
    );
  }
}
