import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_ai_agent_tool/flutter_ai_agent_tool.dart';

void main() {
  test('package exports are available', () {
    // Test that main exports are accessible
    expect(MessageRole.user, isNotNull);
    expect(MessageRole.assistant, isNotNull);
    expect(AIAgentState.idle, isNotNull);
  });

  test('can create basic message', () {
    final message = Message(
      id: '1',
      role: MessageRole.user,
      content: 'Test',
      timestamp: DateTime.now(),
    );

    expect(message.content, 'Test');
    expect(message.role, MessageRole.user);
  });
}
