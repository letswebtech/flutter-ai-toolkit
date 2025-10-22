import '../core/message.dart';
import 'memory_manager.dart';

/// Simple in-memory conversation history
class ConversationMemory implements MemoryManager {
  final List<Message> _messages = [];
  final int? maxMessages;
  final int? maxTokens;

  ConversationMemory({
    this.maxMessages,
    this.maxTokens,
  });

  @override
  Future<void> addMessage(Message message) async {
    _messages.add(message);

    // Limit messages if configured
    if (maxMessages != null && _messages.length > maxMessages!) {
      final toRemove = _messages.length - maxMessages!;
      _messages.removeRange(0, toRemove);
    }

    // TODO: Implement token-based limiting if needed
  }

  @override
  Future<List<Message>> getMessages({int? limit}) async {
    if (limit == null) {
      return List.from(_messages);
    }

    final start = _messages.length > limit ? _messages.length - limit : 0;
    return _messages.sublist(start);
  }

  @override
  Future<void> clear() async {
    _messages.clear();
  }

  @override
  Future<int> count() async {
    return _messages.length;
  }

  @override
  Future<List<Message>> search(String query) async {
    final lowerQuery = query.toLowerCase();
    return _messages
        .where((m) => m.content.toLowerCase().contains(lowerQuery))
        .toList();
  }
}
