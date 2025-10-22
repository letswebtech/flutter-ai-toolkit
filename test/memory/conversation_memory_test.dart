import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_ai_agent_tool/flutter_ai_agent_tool.dart';

void main() {
  group('ConversationMemory', () {
    test('adds and retrieves messages', () async {
      final memory = ConversationMemory();
      final message = Message(
        id: '1',
        role: MessageRole.user,
        content: 'Test',
        timestamp: DateTime.now(),
      );

      await memory.addMessage(message);
      final messages = await memory.getMessages();

      expect(messages.length, 1);
      expect(messages.first.content, 'Test');
    });

    test('respects max messages limit', () async {
      final memory = ConversationMemory(maxMessages: 3);

      for (var i = 0; i < 5; i++) {
        await memory.addMessage(Message(
          id: '$i',
          role: MessageRole.user,
          content: 'Message $i',
          timestamp: DateTime.now(),
        ));
      }

      final messages = await memory.getMessages();
      expect(messages.length, 3);
      expect(messages.first.content, 'Message 2');
      expect(messages.last.content, 'Message 4');
    });

    test('clears all messages', () async {
      final memory = ConversationMemory();

      await memory.addMessage(Message(
        id: '1',
        role: MessageRole.user,
        content: 'Test',
        timestamp: DateTime.now(),
      ));

      await memory.clear();
      final messages = await memory.getMessages();

      expect(messages.length, 0);
    });

    test('counts messages correctly', () async {
      final memory = ConversationMemory();

      await memory.addMessage(Message(
        id: '1',
        role: MessageRole.user,
        content: 'Test 1',
        timestamp: DateTime.now(),
      ));

      await memory.addMessage(Message(
        id: '2',
        role: MessageRole.assistant,
        content: 'Test 2',
        timestamp: DateTime.now(),
      ));

      final count = await memory.count();
      expect(count, 2);
    });

    test('searches messages by content', () async {
      final memory = ConversationMemory();

      await memory.addMessage(Message(
        id: '1',
        role: MessageRole.user,
        content: 'Hello world',
        timestamp: DateTime.now(),
      ));

      await memory.addMessage(Message(
        id: '2',
        role: MessageRole.assistant,
        content: 'Goodbye world',
        timestamp: DateTime.now(),
      ));

      final results = await memory.search('world');
      expect(results.length, 2);

      final helloResults = await memory.search('Hello');
      expect(helloResults.length, 1);
      expect(helloResults.first.content, 'Hello world');
    });

    test('returns limited number of messages', () async {
      final memory = ConversationMemory();

      for (var i = 0; i < 10; i++) {
        await memory.addMessage(Message(
          id: '$i',
          role: MessageRole.user,
          content: 'Message $i',
          timestamp: DateTime.now(),
        ));
      }

      final messages = await memory.getMessages(limit: 3);
      expect(messages.length, 3);
      expect(messages.first.content, 'Message 7');
      expect(messages.last.content, 'Message 9');
    });
  });
}
