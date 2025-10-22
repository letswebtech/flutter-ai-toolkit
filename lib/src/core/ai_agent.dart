import 'dart:async';
import 'package:rxdart/rxdart.dart';
import 'ai_provider.dart';
import 'message.dart';
import '../memory/memory_manager.dart';
import '../tools/tool.dart';

/// Configuration for AI Agent
class AIAgentConfig {
  final String? systemPrompt;
  final String? model;
  final double? temperature;
  final int? maxTokens;
  final int maxToolIterations;
  final bool enableAutoToolExecution;

  const AIAgentConfig({
    this.systemPrompt,
    this.model,
    this.temperature,
    this.maxTokens,
    this.maxToolIterations = 5,
    this.enableAutoToolExecution = true,
  });
}

/// State of the AI Agent
enum AIAgentState {
  idle,
  thinking,
  executingTool,
  streaming,
  error,
}

/// Main AI Agent class
class AIAgent {
  final AIProvider provider;
  final AIAgentConfig config;
  final MemoryManager? memoryManager;
  final Map<String, Tool> tools;

  final _stateController = BehaviorSubject<AIAgentState>.seeded(AIAgentState.idle);
  final _messageController = StreamController<Message>.broadcast();

  Stream<AIAgentState> get stateStream => _stateController.stream;
  Stream<Message> get messageStream => _messageController.stream;
  AIAgentState get currentState => _stateController.value;

  AIAgent({
    required this.provider,
    this.config = const AIAgentConfig(),
    this.memoryManager,
    Map<String, Tool>? tools,
  }) : tools = tools ?? {};

  /// Add a tool to the agent
  void addTool(Tool tool) {
    tools[tool.name] = tool;
  }

  /// Remove a tool from the agent
  void removeTool(String toolName) {
    tools.remove(toolName);
  }

  /// Send a message and get a response
  Future<String> chat(String userMessage) async {
    try {
      _stateController.add(AIAgentState.thinking);

      // Create user message
      final message = Message(
        id: _generateId(),
        role: MessageRole.user,
        content: userMessage,
        timestamp: DateTime.now(),
      );

      // Add to memory
      if (memoryManager != null) {
        await memoryManager!.addMessage(message);
      }
      _messageController.add(message);

      // Get conversation history
      final messages = await _buildMessageList();

      // Get response from provider
      final response = await provider.complete(
        messages: messages,
        model: config.model,
        temperature: config.temperature,
        maxTokens: config.maxTokens,
      );

      // Handle tool calls if present
      if (response.toolCalls != null &&
          response.toolCalls!.isNotEmpty &&
          config.enableAutoToolExecution) {
        return await _handleToolCalls(response, messages);
      }

      // Create assistant message
      final assistantMessage = Message(
        id: _generateId(),
        role: MessageRole.assistant,
        content: response.content,
        timestamp: DateTime.now(),
        metadata: response.metadata,
      );

      if (memoryManager != null) {
        await memoryManager!.addMessage(assistantMessage);
      }
      _messageController.add(assistantMessage);

      _stateController.add(AIAgentState.idle);
      return response.content;
    } catch (e) {
      _stateController.add(AIAgentState.error);
      rethrow;
    }
  }

  /// Send a message and stream the response
  Stream<String> chatStream(String userMessage) async* {
    try {
      _stateController.add(AIAgentState.streaming);

      // Create user message
      final message = Message(
        id: _generateId(),
        role: MessageRole.user,
        content: userMessage,
        timestamp: DateTime.now(),
      );

      if (memoryManager != null) {
        await memoryManager!.addMessage(message);
      }
      _messageController.add(message);

      // Get conversation history
      final messages = await _buildMessageList();

      // Stream response
      final buffer = StringBuffer();
      await for (final chunk in provider.stream(
        messages: messages,
        model: config.model,
        temperature: config.temperature,
        maxTokens: config.maxTokens,
      )) {
        if (chunk.content != null) {
          buffer.write(chunk.content);
          yield chunk.content!;
        }

        if (chunk.isDone) {
          // Save complete response to memory
          final assistantMessage = Message(
            id: _generateId(),
            role: MessageRole.assistant,
            content: buffer.toString(),
            timestamp: DateTime.now(),
          );

          if (memoryManager != null) {
            await memoryManager!.addMessage(assistantMessage);
          }
          _messageController.add(assistantMessage);
        }
      }

      _stateController.add(AIAgentState.idle);
    } catch (e) {
      _stateController.add(AIAgentState.error);
      rethrow;
    }
  }

  /// Handle tool calls from the AI
  Future<String> _handleToolCalls(
    AIResponse response,
    List<Message> previousMessages,
  ) async {
    var iterations = 0;
    var currentMessages = List<Message>.from(previousMessages);
    var currentResponse = response;

    while (currentResponse.toolCalls != null &&
        currentResponse.toolCalls!.isNotEmpty &&
        iterations < config.maxToolIterations) {
      _stateController.add(AIAgentState.executingTool);

      // Execute tool calls
      for (final toolCall in currentResponse.toolCalls!) {
        final tool = tools[toolCall.name];
        if (tool == null) {
          throw Exception('Tool not found: ${toolCall.name}');
        }

        // Execute tool
        final toolResult = await tool.execute(toolCall.arguments);

        // Add tool result to messages
        final toolMessage = Message(
          id: _generateId(),
          role: MessageRole.tool,
          content: toolResult,
          timestamp: DateTime.now(),
          toolCallId: toolCall.id,
        );
        currentMessages.add(toolMessage);
      }

      // Get next response
      _stateController.add(AIAgentState.thinking);
      currentResponse = await provider.complete(
        messages: currentMessages,
        model: config.model,
        temperature: config.temperature,
        maxTokens: config.maxTokens,
      );

      iterations++;
    }

    // Save final response
    final assistantMessage = Message(
      id: _generateId(),
      role: MessageRole.assistant,
      content: currentResponse.content,
      timestamp: DateTime.now(),
    );

    if (memoryManager != null) {
      await memoryManager!.addMessage(assistantMessage);
    }
    _messageController.add(assistantMessage);

    return currentResponse.content;
  }

  /// Build the message list for the provider
  Future<List<Message>> _buildMessageList() async {
    final messages = <Message>[];

    // Add system prompt if configured
    if (config.systemPrompt != null && config.systemPrompt!.isNotEmpty) {
      messages.add(Message(
        id: _generateId(),
        role: MessageRole.system,
        content: config.systemPrompt!,
        timestamp: DateTime.now(),
      ));
    }

    // Add conversation history from memory
    if (memoryManager != null) {
      final history = await memoryManager!.getMessages();
      messages.addAll(history);
    }

    return messages;
  }

  /// Generate a unique ID
  String _generateId() {
    return DateTime.now().millisecondsSinceEpoch.toString();
  }

  /// Clear conversation history
  Future<void> clearHistory() async {
    if (memoryManager != null) {
      await memoryManager!.clear();
    }
  }

  /// Dispose resources
  void dispose() {
    _stateController.close();
    _messageController.close();
    provider.dispose();
  }
}
