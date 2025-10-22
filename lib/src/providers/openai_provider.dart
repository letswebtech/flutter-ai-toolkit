import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../core/ai_provider.dart';
import '../core/message.dart';

/// OpenAI provider configuration
class OpenAIConfig extends AIProviderConfig {
  final String model;

  const OpenAIConfig({
    required super.apiKey,
    this.model = 'gpt-4',
    super.baseUrl = 'https://api.openai.com/v1',
    super.headers,
    super.timeout,
  });
}

/// OpenAI provider implementation
class OpenAIProvider implements AIProvider {
  final OpenAIConfig config;
  final http.Client _client;

  OpenAIProvider({
    required this.config,
    http.Client? client,
  }) : _client = client ?? http.Client();

  @override
  String get name => 'OpenAI';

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
    final response = await _client.get(
      Uri.parse('${config.baseUrl}/models'),
      headers: _buildHeaders(),
    );

    if (response.statusCode != 200) {
      throw Exception('Invalid OpenAI API key or configuration');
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
      throw Exception('OpenAI API error: ${response.body}');
    }

    final data = jsonDecode(response.body);
    final choice = data['choices'][0];
    final message = choice['message'];

    return AIResponse(
      content: message['content'] ?? '',
      finishReason: choice['finish_reason'],
      toolCalls: _parseToolCalls(message['tool_calls']),
      tokensUsed: data['usage']?['total_tokens'],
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
      'model': model ?? config.model,
      'messages': messages.map(_messageToJson).toList(),
      'stream': true,
      if (temperature != null) 'temperature': temperature,
      if (maxTokens != null) 'max_tokens': maxTokens,
      ...?additionalParams,
    };

    final request = http.Request(
      'POST',
      Uri.parse('${config.baseUrl}/chat/completions'),
    );
    request.headers.addAll(_buildHeaders());
    request.body = jsonEncode(body);

    final response = await _client.send(request).timeout(config.timeout);

    if (response.statusCode != 200) {
      throw Exception('OpenAI API error: ${response.statusCode}');
    }

    await for (final chunk in response.stream
        .transform(utf8.decoder)
        .transform(const LineSplitter())) {
      if (chunk.isEmpty || !chunk.startsWith('data: ')) continue;

      final data = chunk.substring(6);
      if (data == '[DONE]') {
        yield const AIStreamChunk(isDone: true);
        break;
      }

      try {
        final json = jsonDecode(data);
        final choice = json['choices'][0];
        final delta = choice['delta'];
        final content = delta['content'];

        if (content != null) {
          yield AIStreamChunk(
            content: content,
            isDone: false,
          );
        }

        if (choice['finish_reason'] != null) {
          yield AIStreamChunk(
            isDone: true,
            finishReason: choice['finish_reason'],
          );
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
      'Authorization': 'Bearer ${config.apiKey}',
      ...?config.headers,
    };
  }

  Map<String, dynamic> _messageToJson(Message message) {
    return {
      'role': message.role.name,
      'content': message.content,
      if (message.toolCalls != null)
        'tool_calls': message.toolCalls!.map((tc) => {
              'id': tc.id,
              'type': 'function',
              'function': {
                'name': tc.name,
                'arguments': jsonEncode(tc.arguments),
              },
            }).toList(),
      if (message.toolCallId != null) 'tool_call_id': message.toolCallId,
    };
  }

  List<ToolCall>? _parseToolCalls(dynamic toolCalls) {
    if (toolCalls == null) return null;

    return (toolCalls as List).map((tc) {
      final function = tc['function'];
      return ToolCall(
        id: tc['id'],
        name: function['name'],
        arguments: jsonDecode(function['arguments']),
      );
    }).toList();
  }

  @override
  void dispose() {
    _client.close();
  }
}
