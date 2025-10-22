import '../core/message.dart';
import 'memory_manager.dart';

/// Memory that keeps only the most recent messages in a sliding window
class SlidingWindowMemory implements MemoryManager {
  final List<Message> _messages = [];
  final int windowSize;
  final bool keepSystemMessages;

  SlidingWindowMemory({
    required this.windowSize,
    this.keepSystemMessages = true,
  });

  @override
  Future<void> addMessage(Message message) async {
    _messages.add(message);
    _enforceWindow();
  }

  @override
  Future<List<Message>> getMessages({int? limit}) async {
    final messages = List<Message>.from(_messages);

    if (limit != null && messages.length > limit) {
      final start = messages.length - limit;
      return messages.sublist(start);
    }

    return messages;
  }

  @override
  Future<void> clear() async {
    if (keepSystemMessages) {
      _messages.removeWhere((m) => m.role != MessageRole.system);
    } else {
      _messages.clear();
    }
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

  void _enforceWindow() {
    if (keepSystemMessages) {
      // Separate system messages from others
      final systemMessages = _messages.where((m) => m.role == MessageRole.system).toList();
      final otherMessages = _messages.where((m) => m.role != MessageRole.system).toList();

      // Keep only the most recent non-system messages within window
      if (otherMessages.length > windowSize) {
        final toRemove = otherMessages.length - windowSize;
        otherMessages.removeRange(0, toRemove);
      }

      // Rebuild messages list
      _messages.clear();
      _messages.addAll(systemMessages);
      _messages.addAll(otherMessages);
    } else {
      // Simple sliding window without preserving system messages
      if (_messages.length > windowSize) {
        final toRemove = _messages.length - windowSize;
        _messages.removeRange(0, toRemove);
      }
    }
  }
}
