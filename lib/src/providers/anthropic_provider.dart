import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../core/ai_provider.dart';
import '../core/message.dart';

/// Anthropic provider configuration
class AnthropicConfig extends AIProviderConfig {
  final String model;
  final String apiVersion;

  const AnthropicConfig({
    required super.apiKey,
    this.model = 'claude-3-5-sonnet-20241022',
    this.apiVersion = '2023-06-01',
    super.baseUrl = 'https://api.anthropic.com/v1',
    super.headers,
    super.timeout,
  });
}

/// Anthropic provider implementation
class AnthropicProvider implements AIProvider {
  final AnthropicConfig config;
  final http.Client _client;

  AnthropicProvider({
    required this.config,
    http.Client? client,
  }) : _client = client ?? http.Client();

  @override
  String get name => 'Anthropic';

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
    // Anthropic doesn't have a simple validation endpoint
    // We'll consider it valid if the API key is provided
    if (config.apiKey.isEmpty) {
      throw Exception('Invalid Anthropic API key');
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
    final body = _buildRequestBody(
      messages: messages,
      model: model,
      temperature: temperature,
      maxTokens: maxTokens,
      additionalParams: additionalParams,
    );

    final response = await _client
        .post(
          Uri.parse('${config.baseUrl}/messages'),
          headers: _buildHeaders(),
          body: jsonEncode(body),
        )
        .timeout(config.timeout);

    if (response.statusCode != 200) {
      throw Exception('Anthropic API error: ${response.body}');
    }

    final data = jsonDecode(response.body);
    final content = data['content'][0];

    return AIResponse(
      content: content['text'] ?? '',
      finishReason: data['stop_reason'],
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
    final body = _buildRequestBody(
      messages: messages,
      model: model,
      temperature: temperature,
      maxTokens: maxTokens,
      additionalParams: additionalParams,
      stream: true,
    );

    final request = http.Request(
      'POST',
      Uri.parse('${config.baseUrl}/messages'),
    );
    request.headers.addAll(_buildHeaders());
    request.body = jsonEncode(body);

    final response = await _client.send(request).timeout(config.timeout);

    if (response.statusCode != 200) {
      throw Exception('Anthropic API error: ${response.statusCode}');
    }

    await for (final chunk in response.stream
        .transform(utf8.decoder)
        .transform(const LineSplitter())) {
      if (chunk.isEmpty || !chunk.startsWith('data: ')) continue;

      final data = chunk.substring(6);

      try {
        final json = jsonDecode(data);
        final type = json['type'];

        if (type == 'content_block_delta') {
          final delta = json['delta'];
          if (delta['text'] != null) {
            yield AIStreamChunk(
              content: delta['text'],
              isDone: false,
            );
          }
        } else if (type == 'message_stop') {
          yield const AIStreamChunk(isDone: true);
        }
      } catch (e) {
        // Skip malformed chunks
        continue;
      }
    }
  }

  Map<String, String> _buildHeaders() {
    return {
      'Content-Type': 'application/json',
      'x-api-key': config.apiKey,
      'anthropic-version': config.apiVersion,
      ...?config.headers,
    };
  }

  Map<String, dynamic> _buildRequestBody({
    required List<Message> messages,
    String? model,
    double? temperature,
    int? maxTokens,
    Map<String, dynamic>? additionalParams,
    bool stream = false,
  }) {
    // Separate system messages from other messages
    final systemMessages = messages.where((m) => m.role == MessageRole.system);
    final conversationMessages = messages.where((m) => m.role != MessageRole.system);

    return {
      'model': model ?? config.model,
      'messages': conversationMessages.map(_messageToJson).toList(),
      'max_tokens': maxTokens ?? 1024,
      if (systemMessages.isNotEmpty)
        'system': systemMessages.map((m) => m.content).join('\n'),
      if (temperature != null) 'temperature': temperature,
      if (stream) 'stream': true,
      ...?additionalParams,
    };
  }

  Map<String, dynamic> _messageToJson(Message message) {
    return {
      'role': message.role == MessageRole.assistant ? 'assistant' : 'user',
      'content': message.content,
    };
  }

  @override
  void dispose() {
    _client.close();
  }
}
