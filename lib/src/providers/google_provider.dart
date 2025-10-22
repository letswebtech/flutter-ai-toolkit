import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../core/ai_provider.dart';
import '../core/message.dart';

/// Google AI provider configuration
class GoogleAIConfig extends AIProviderConfig {
  final String model;

  const GoogleAIConfig({
    required super.apiKey,
    this.model = 'gemini-pro',
    super.baseUrl = 'https://generativelanguage.googleapis.com/v1beta',
    super.headers,
    super.timeout,
  });
}

/// Google AI provider implementation
class GoogleAIProvider implements AIProvider {
  final GoogleAIConfig config;
  final http.Client _client;

  GoogleAIProvider({
    required this.config,
    http.Client? client,
  }) : _client = client ?? http.Client();

  @override
  String get name => 'Google AI';

  @override
  Future<bool> isAvailable() async {
    try {
      await validate();
      return true;
    } catch (e) {
      return false;
    }
  }

  @override
  Future<void> validate() async {
    if (config.apiKey.isEmpty) {
      throw Exception('Invalid Google AI API key');
    }
  }

  @override
  Future<AIResponse> complete({
    required List<Message> messages,
    String? model,
    double? temperature,
    int? maxTokens,
    Map<String, dynamic>? additionalParams,
  }) async {
    final body = {
      'contents': _messagesToContents(messages),
      'generationConfig': {
        if (temperature != null) 'temperature': temperature,
        if (maxTokens != null) 'maxOutputTokens': maxTokens,
        ...?additionalParams,
      },
    };

    final modelName = model ?? config.model;
    final url = '${config.baseUrl}/models/$modelName:generateContent?key=${config.apiKey}';

    final response = await _client
        .post(
          Uri.parse(url),
          headers: _buildHeaders(),
          body: jsonEncode(body),
        )
        .timeout(config.timeout);

    if (response.statusCode != 200) {
      throw Exception('Google AI API error: ${response.body}');
    }

    final data = jsonDecode(response.body);
    final candidates = data['candidates'];

    if (candidates == null || candidates.isEmpty) {
      throw Exception('No response from Google AI');
    }

    final content = candidates[0]['content'];
    final parts = content['parts'];
    final text = parts[0]['text'] ?? '';

    return AIResponse(
      content: text,
      finishReason: candidates[0]['finishReason'],
      metadata: data,
    );
  }

  @override
  Stream<AIStreamChunk> stream({
    required List<Message> messages,
    String? model,
    double? temperature,
    int? maxTokens,
    Map<String, dynamic>? additionalParams,
  }) async* {
    final body = {
      'contents': _messagesToContents(messages),
      'generationConfig': {
        if (temperature != null) 'temperature': temperature,
        if (maxTokens != null) 'maxOutputTokens': maxTokens,
        ...?additionalParams,
      },
    };

    final modelName = model ?? config.model;
    final url = '${config.baseUrl}/models/$modelName:streamGenerateContent?key=${config.apiKey}';

    final request = http.Request('POST', Uri.parse(url));
    request.headers.addAll(_buildHeaders());
    request.body = jsonEncode(body);

    final response = await _client.send(request).timeout(config.timeout);

    if (response.statusCode != 200) {
      throw Exception('Google AI API error: ${response.statusCode}');
    }

    await for (final chunk in response.stream
        .transform(utf8.decoder)
        .transform(const LineSplitter())) {
      if (chunk.isEmpty) continue;

      try {
        final json = jsonDecode(chunk);
        final candidates = json['candidates'];

        if (candidates != null && candidates.isNotEmpty) {
          final content = candidates[0]['content'];
          final parts = content['parts'];

          if (parts != null && parts.isNotEmpty) {
            final text = parts[0]['text'];
            if (text != null) {
              yield AIStreamChunk(
                content: text,
                isDone: false,
              );
            }
          }

          final finishReason = candidates[0]['finishReason'];
          if (finishReason != null) {
            yield AIStreamChunk(
              isDone: true,
              finishReason: finishReason,
            );
          }
        }
      } catch (e) {
        // Skip malformed chunks
        continue;
      }
    }

    yield const AIStreamChunk(isDone: true);
  }

  Map<String, String> _buildHeaders() {
    return {
      'Content-Type': 'application/json',
      ...?config.headers,
    };
  }

  List<Map<String, dynamic>> _messagesToContents(List<Message> messages) {
    return messages.where((m) => m.role != MessageRole.system).map((message) {
      return {
        'role': message.role == MessageRole.assistant ? 'model' : 'user',
        'parts': [
          {'text': message.content}
        ],
      };
    }).toList();
  }

  @override
  void dispose() {
    _client.close();
  }
}
