import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_ai_agent_tool/flutter_ai_agent_tool.dart';

void main() {
  group('Message', () {
    test('creates a message with all properties', () {
      final timestamp = DateTime.now();
      final message = Message(
        id: '123',
        role: MessageRole.user,
        content: 'Hello',
        timestamp: timestamp,
      );

      expect(message.id, '123');
      expect(message.role, MessageRole.user);
      expect(message.content, 'Hello');
      expect(message.timestamp, timestamp);
    });

    test('supports JSON serialization', () {
      final timestamp = DateTime.now();
      final message = Message(
        id: '123',
        role: MessageRole.assistant,
        content: 'Hi there',
        timestamp: timestamp,
      );

      final json = message.toJson();
      final decoded = Message.fromJson(json);

      expect(decoded.id, message.id);
      expect(decoded.role, message.role);
      expect(decoded.content, message.content);
    });

    test('copyWith creates a new instance with updated values', () {
      final message = Message(
        id: '123',
        role: MessageRole.user,
        content: 'Original',
        timestamp: DateTime.now(),
      );

      final updated = message.copyWith(content: 'Updated');

      expect(updated.id, message.id);
      expect(updated.content, 'Updated');
      expect(updated.role, message.role);
    });
  });

  group('ToolCall', () {
    test('creates a tool call with arguments', () {
      final toolCall = ToolCall(
        id: 'call_123',
        name: 'calculator',
        arguments: {'expression': '2 + 2'},
      );

      expect(toolCall.id, 'call_123');
      expect(toolCall.name, 'calculator');
      expect(toolCall.arguments['expression'], '2 + 2');
    });

    test('supports JSON serialization', () {
      final toolCall = ToolCall(
        id: 'call_123',
        name: 'get_weather',
        arguments: {'location': 'New York'},
      );

      final json = toolCall.toJson();
      final decoded = ToolCall.fromJson(json);

      expect(decoded.id, toolCall.id);
      expect(decoded.name, toolCall.name);
      expect(decoded.arguments, toolCall.arguments);
    });
  });
}
