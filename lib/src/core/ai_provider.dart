import 'message.dart';

/// Configuration for AI provider
abstract class AIProviderConfig {
  final String apiKey;
  final String? baseUrl;
  final Map<String, String>? headers;
  final Duration timeout;

  const AIProviderConfig({
    required this.apiKey,
    this.baseUrl,
    this.headers,
    this.timeout = const Duration(seconds: 60),
  });
}

/// Response from AI provider
class AIResponse {
  final String content;
  final String? finishReason;
  final Map<String, dynamic>? metadata;
  final List<ToolCall>? toolCalls;
  final int? tokensUsed;

  const AIResponse({
    required this.content,
    this.finishReason,
    this.metadata,
    this.toolCalls,
    this.tokensUsed,
  });
}

/// Streaming chunk from AI provider
class AIStreamChunk {
  final String? content;
  final bool isDone;
  final List<ToolCall>? toolCalls;
  final String? finishReason;

  const AIStreamChunk({
    this.content,
    required this.isDone,
    this.toolCalls,
    this.finishReason,
  });
}

/// Base interface for AI providers
abstract class AIProvider {
  /// Get the provider name
  String get name;

  /// Check if the provider is available
  Future<bool> isAvailable();

  /// Send a completion request (non-streaming)
  Future<AIResponse> complete({
    required List<Message> messages,
    String? model,
    double? temperature,
    int? maxTokens,
    Map<String, dynamic>? additionalParams,
  });

  /// Send a completion request (streaming)
  Stream<AIStreamChunk> stream({
    required List<Message> messages,
    String? model,
    double? temperature,
    int? maxTokens,
    Map<String, dynamic>? additionalParams,
  });

  /// Validate the configuration
  Future<void> validate();

  /// Dispose resources
  void dispose();
}
