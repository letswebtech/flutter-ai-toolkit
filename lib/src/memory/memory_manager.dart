import '../core/message.dart';

/// Base interface for memory management
abstract class MemoryManager {
  /// Add a message to memory
  Future<void> addMessage(Message message);

  /// Get all messages from memory
  Future<List<Message>> getMessages({int? limit});

  /// Clear all messages
  Future<void> clear();

  /// Get the total number of messages
  Future<int> count();

  /// Search messages by content
  Future<List<Message>> search(String query);
}
