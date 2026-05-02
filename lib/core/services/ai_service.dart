import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../../config/constants.dart';

enum AIProvider { gemini, openai, groq, huggingface }

/// Service for AI API calls with fallback logic (Gemini -> OpenAI -> Groq -> HuggingFace)
class AIService {
  static Future<String> _executeWithFallback({
    required List<Map<String, String>> messages,
    required double temperature,
    required int maxTokens,
  }) async {
    final providers = [
      AIProvider.groq,
      AIProvider.gemini,
      AIProvider.huggingface,
      AIProvider.openai,
    ];

    List<String> errors = [];

    for (var provider in providers) {
      try {
        switch (provider) {
          case AIProvider.gemini:
            if (AppConstants.geminiApiKey.isEmpty ||
                AppConstants.geminiApiKey.contains('YOUR_')) continue;
            return await _callGemini(messages, temperature, maxTokens);
          case AIProvider.openai:
            if (AppConstants.openAiApiKey.isEmpty ||
                AppConstants.openAiApiKey.contains('YOUR_')) continue;
            return await _callOpenAI(messages, temperature, maxTokens);
          case AIProvider.groq:
            if (AppConstants.groqApiKey.isEmpty ||
                AppConstants.groqApiKey.contains('YOUR_')) continue;
            return await _callGroq(messages, temperature, maxTokens);
          case AIProvider.huggingface:
            if (AppConstants.huggingFaceApiKey.isEmpty ||
                AppConstants.huggingFaceApiKey.contains('YOUR_')) continue;
            return await _callHuggingFace(messages, temperature, maxTokens);
        }
      } catch (e) {
        errors.add('${provider.name}: $e');
        debugPrint('AI Provider ${provider.name} failed: $e');
        continue;
      }
    }

    if (errors.isEmpty) {
      throw Exception(
          'No valid API keys found. Please configure API keys in AppConstants.');
    }
    throw Exception('All AI providers failed. Errors:\n${errors.join('\n')}');
  }

  static Future<String> _callOpenAI(List<Map<String, String>> messages,
      double temperature, int maxTokens) async {
    final response = await http.post(
      Uri.parse('https://api.openai.com/v1/chat/completions'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer ${AppConstants.openAiApiKey}',
      },
      body: jsonEncode({
        'model': AppConstants.openAiModel,
        'messages': messages,
        'temperature': temperature,
        'max_tokens': maxTokens,
      }),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(utf8.decode(response.bodyBytes));
      return data['choices'][0]['message']['content'] as String;
    }
    throw Exception('OpenAI Error ${response.statusCode}: ${response.body}');
  }

  static Future<String> _callGroq(List<Map<String, String>> messages,
      double temperature, int maxTokens) async {
    final response = await http.post(
      Uri.parse('https://api.groq.com/openai/v1/chat/completions'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer ${AppConstants.groqApiKey}',
      },
      body: jsonEncode({
        'model': 'llama-3.1-8b-instant',
        'messages': messages,
        'temperature': temperature,
        'max_tokens': maxTokens,
      }),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(utf8.decode(response.bodyBytes));
      return data['choices'][0]['message']['content'] as String;
    }
    throw Exception('Groq Error ${response.statusCode}: ${response.body}');
  }

  static Future<String> _callHuggingFace(List<Map<String, String>> messages,
      double temperature, int maxTokens) async {
    final response = await http.post(
      Uri.parse(
          'https://api-inference.huggingface.co/models/meta-llama/Llama-3.2-3B-Instruct/v1/chat/completions'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer ${AppConstants.huggingFaceApiKey}',
      },
      body: jsonEncode({
        'model': 'meta-llama/Llama-3.2-3B-Instruct',
        'messages': messages,
        'temperature': temperature,
        'max_tokens': maxTokens,
      }),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(utf8.decode(response.bodyBytes));
      return data['choices'][0]['message']['content'] as String;
    }
    throw Exception(
        'HuggingFace Error ${response.statusCode}: ${response.body}');
  }

  static Future<String> _callGemini(List<Map<String, String>> messages,
      double temperature, int maxTokens) async {
    List<Map<String, dynamic>> geminiContents = [];
    Map<String, dynamic>? systemInstruction;

    for (var m in messages) {
      if (m['role'] == 'system') {
        systemInstruction = {
          'parts': [
            {'text': m['content']}
          ]
        };
      } else {
        geminiContents.add({
          'role': m['role'] == 'assistant' ? 'model' : 'user',
          'parts': [
            {'text': m['content']}
          ]
        });
      }
    }

    final body = {
      'contents': geminiContents,
      if (systemInstruction != null) 'systemInstruction': systemInstruction,
      'generationConfig': {
        'temperature': temperature,
        'maxOutputTokens': maxTokens,
      }
    };

    final response = await http.post(
      Uri.parse(
          'https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent?key=${AppConstants.geminiApiKey}'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(body),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(utf8.decode(response.bodyBytes));
      return data['candidates'][0]['content']['parts'][0]['text'] as String;
    }
    throw Exception('Gemini Error ${response.statusCode}: ${response.body}');
  }

  /// Generate AI completion with the given prompt
  static Future<String> generateCompletion({
    required String systemPrompt,
    required String userPrompt,
    double temperature = 0.7,
    int maxTokens = 2000,
    bool enforceLanguage = true,
  }) async {
    String finalSystemPrompt = systemPrompt;
    
    if (enforceLanguage) {
      final prefs = await SharedPreferences.getInstance();
      final isArabic = prefs.getBool('isArabic') ?? true;
      if (isArabic) {
        finalSystemPrompt += '\n\nIMPORTANT: You must always respond entirely in Arabic language, regardless of the input language. Translate all output to Arabic.';
      } else {
        finalSystemPrompt += '\n\nIMPORTANT: You must always respond entirely in English language, regardless of the input language. Translate all output to English.';
      }
    } else {
      finalSystemPrompt += '\n\nIMPORTANT: You MUST generate the output in the EXACT SAME LANGUAGE as the provided text. Do not translate it. For example, if the text is in Turkish, generate the quiz in Turkish. If the text is in Spanish, generate the quiz in Spanish.';
    }

    final messages = [
      {'role': 'system', 'content': finalSystemPrompt},
      {'role': 'user', 'content': _truncateText(userPrompt)},
    ];
    return await _executeWithFallback(
      messages: messages,
      temperature: temperature,
      maxTokens: maxTokens,
    );
  }

  /// Generate chat completion with conversation history
  static Future<String> generateChatCompletion({
    required String systemPrompt,
    required List<Map<String, String>> messages,
    double temperature = 0.7,
    int maxTokens = 1500,
    bool enforceLanguage = true,
  }) async {
    String finalSystemPrompt = _truncateText(systemPrompt, maxChars: 8000);

    if (enforceLanguage) {
      final prefs = await SharedPreferences.getInstance();
      final isArabic = prefs.getBool('isArabic') ?? true;
      if (isArabic) {
        finalSystemPrompt += '\n\nIMPORTANT: You must always respond entirely in Arabic language, regardless of the input language.';
      } else {
        finalSystemPrompt += '\n\nIMPORTANT: You must always respond entirely in English language, regardless of the input language.';
      }
    }

    final allMessages = [
      {'role': 'system', 'content': finalSystemPrompt},
      ...messages.map((m) => {'role': m['role']!, 'content': m['content']!}),
    ];
    return await _executeWithFallback(
      messages: allMessages,
      temperature: temperature,
      maxTokens: maxTokens,
    );
  }

  /// Generate a summary of the given text
  static Future<String> generateSummary({
    required String text,
    required String type,
  }) async {
    String prompt;
    switch (type) {
      case 'short':
        prompt = AppConstants.summaryPromptShort.replaceAll('{text}', text);
        break;
      case 'medium':
        prompt = AppConstants.summaryPromptMedium.replaceAll('{text}', text);
        break;
      case 'detailed':
        prompt = AppConstants.summaryPromptDetailed.replaceAll('{text}', text);
        break;
      default:
        prompt = AppConstants.summaryPromptMedium.replaceAll('{text}', text);
    }

    return await generateCompletion(
      systemPrompt:
          'You are an expert study assistant. Create clear, well-structured summaries that help students learn effectively.',
      userPrompt: prompt,
      maxTokens: type == 'detailed' ? 3000 : (type == 'short' ? 500 : 1500),
    );
  }

  /// Generate quiz questions from text
  static Future<String> generateQuiz({
    required String text,
    int questionCount = 10,
    String quizType = 'mcq',
  }) async {
    String prompt;
    switch (quizType) {
      case 'tf':
        prompt = AppConstants.quizPromptTF
            .replaceAll('{text}', text)
            .replaceAll('{count}', questionCount.toString());
        break;
      case 'essay':
        prompt = AppConstants.quizPromptEssay
            .replaceAll('{text}', text)
            .replaceAll('{count}', questionCount.toString());
        break;
      case 'mcq':
      default:
        prompt = AppConstants.quizPromptMCQ
            .replaceAll('{text}', text)
            .replaceAll('{count}', questionCount.toString());
    }

    return await generateCompletion(
      systemPrompt:
          'You are a quiz generator. Create challenging but fair questions. Always respond with valid JSON (keys must be: question, options, correctAnswer, explanation).',
      userPrompt: prompt,
      temperature: 0.8,
      maxTokens: 3000,
      enforceLanguage: false, // Quizzes must match the document's language!
    );
  }

  /// Generate a simplified explanation
  static Future<String> generateExplanation({
    required String text,
  }) async {
    final prompt = AppConstants.explainSimplePrompt.replaceAll('{text}', text);

    return await generateCompletion(
      systemPrompt:
          'You are a friendly teacher who explains complex topics in simple, easy-to-understand language.',
      userPrompt: prompt,
      maxTokens: 2000,
    );
  }

  /// Chat with document context
  static Future<String> chatWithDocument({
    required String documentText,
    required List<Map<String, String>> conversationHistory,
    required String userMessage,
  }) async {
    final systemPrompt =
        AppConstants.chatSystemPrompt.replaceAll('{text}', documentText);

    final messages = [
      ...conversationHistory,
      {'role': 'user', 'content': userMessage},
    ];

    return await generateChatCompletion(
      systemPrompt: systemPrompt,
      messages: messages,
    );
  }

  /// Truncate text to avoid exceeding OpenAI token limits
  /// ~4 chars per token, gpt-4o-mini supports 128k but we limit to avoid cost
  static String _truncateText(String text, {int maxChars = 12000}) {
    if (text.length <= maxChars) return text;
    return '${text.substring(0, maxChars)}\n\n[Text truncated — original was ${text.length} characters]';
  }
}
