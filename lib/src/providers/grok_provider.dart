import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../core/ai_provider.dart';
import '../core/message.dart';

/// xAI Grok provider configuration
class GrokConfig extends AIProviderConfig {
  final String model;

  const GrokConfig({
    required super.apiKey,
    this.model = 'grok-beta',
    super.baseUrl = 'https://api.x.ai/v1',
    super.headers,
    super.timeout,
  });
}

/// xAI Grok provider implementation
///
/// Supports Grok models with OpenAI-compatible API
class GrokProvider implements AIProvider {
  final GrokConfig config;
  final http.Client _client;

  GrokProvider({
    required this.config,
    http.Client? client,
  }) : _client = client ?? http.Client();

  @override
  String get name => 'xAI (Grok)';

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
    // xAI API validation - simple check
    try {
      final response = await _client
          .get(
            Uri.parse('${config.baseUrl}/models'),
            headers: _buildHeaders(),
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode != 200) {
        throw Exception('Invalid xAI API key or configuration');
      }
    } catch (e) {
      throw Exception('Failed to validate xAI API key: $e');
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
      'model': model ?? config.model,
      'messages': messages.map(_messageToJson).toList(),
      if (temperature != null) 'temperature': temperature,
      if (maxTokens != null) 'max_tokens': maxTokens,
      ...?additionalParams,
    };

    final response = await _client
        .post(
          Uri.parse('${config.baseUrl}/chat/completions'),
          headers: _buildHeaders(),
          body: jsonEncode(body),
        )
        .timeout(config.timeout);

    if (response.statusCode != 200) {
      throw Exception('Grok API error: ${response.body}');
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final choice = data['choices'][0] as Map<String, dynamic>;
    final message = choice['message'] as Map<String, dynamic>;

    return AIResponse(
      content: message['content'] as String? ?? '',
      finishReason: choice['finish_reason'] as String?,
      metadata: data,
      tokensUsed: (data['usage'] as Map<String, dynamic>?)?['total_tokens'] as int?,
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
      'model': model ?? config.model,
      'messages': messages.map(_messageToJson).toList(),
      if (temperature != null) 'temperature': temperature,
      if (maxTokens != null) 'max_tokens': maxTokens,
      'stream': true,
      ...?additionalParams,
    };

    final request = http.Request(
      'POST',
      Uri.parse('${config.baseUrl}/chat/completions'),
    );

    request.headers.addAll(_buildHeaders());
    request.body = jsonEncode(body);

    final streamedResponse = await _client.send(request).timeout(config.timeout);

    if (streamedResponse.statusCode != 200) {
      throw Exception('Grok API stream error: ${streamedResponse.statusCode}');
    }

    await for (final chunk in streamedResponse.stream.transform(utf8.decoder)) {
      final lines = chunk.split('\n');
      for (final line in lines) {
        if (line.startsWith('data: ')) {
          final data = line.substring(6).trim();
          if (data == '[DONE]') {
            yield const AIStreamChunk(isDone: true);
            continue;
          }

          try {
            final json = jsonDecode(data) as Map<String, dynamic>;
            final choices = json['choices'] as List<dynamic>?;

            if (choices != null && choices.isNotEmpty) {
              final choice = choices[0] as Map<String, dynamic>;
              final delta = choice['delta'] as Map<String, dynamic>?;

              if (delta != null && delta['content'] != null) {
                yield AIStreamChunk(
                  content: delta['content'] as String,
                  isDone: false,
                  finishReason: choice['finish_reason'] as String?,
                );
              }
            }
          } catch (e) {
            // Skip invalid JSON chunks
          }
        }
      }
    }
  }

  Map<String, String> _buildHeaders() {
    return {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer ${config.apiKey}',
      ...?config.headers,
    };
  }

  Map<String, dynamic> _messageToJson(Message message) {
    final json = <String, dynamic>{
      'role': message.role.name,
      'content': message.content,
    };

    if (message.toolCalls != null && message.toolCalls!.isNotEmpty) {
      json['tool_calls'] = message.toolCalls!.map((tc) => tc.toJson()).toList();
    }

    if (message.toolCallId != null) {
      json['tool_call_id'] = message.toolCallId;
    }

    return json;
  }

  @override
  void dispose() {
    _client.close();
  }
}
