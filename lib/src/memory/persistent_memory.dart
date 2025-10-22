import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/message.dart';
import 'memory_manager.dart';

/// Persistent memory using shared preferences
class PersistentMemory implements MemoryManager {
  final String conversationId;
  final int? maxMessages;
  SharedPreferences? _prefs;

  PersistentMemory({
    required this.conversationId,
    this.maxMessages,
  });

  Future<void> _ensureInitialized() async {
    _prefs ??= await SharedPreferences.getInstance();
  }

  String get _key => 'conversation_$conversationId';

  @override
  Future<void> addMessage(Message message) async {
    await _ensureInitialized();

    final messages = await getMessages();
    messages.add(message);

    // Limit messages if configured
    if (maxMessages != null && messages.length > maxMessages!) {
      final toRemove = messages.length - maxMessages!;
      messages.removeRange(0, toRemove);
    }

    await _saveMessages(messages);
  }

  @override
  Future<List<Message>> getMessages({int? limit}) async {
    await _ensureInitialized();

    final jsonString = _prefs!.getString(_key);
    if (jsonString == null) {
      return [];
    }

    final List<dynamic> jsonList = jsonDecode(jsonString);
    final messages = jsonList.map((json) => Message.fromJson(json)).toList();

    if (limit == null) {
      return messages;
    }

    final start = messages.length > limit ? messages.length - limit : 0;
    return messages.sublist(start);
  }

  @override
  Future<void> clear() async {
    await _ensureInitialized();
    await _prefs!.remove(_key);
  }

  @override
  Future<int> count() async {
    final messages = await getMessages();
    return messages.length;
  }

  @override
  Future<List<Message>> search(String query) async {
    final messages = await getMessages();
    final lowerQuery = query.toLowerCase();
    return messages
        .where((m) => m.content.toLowerCase().contains(lowerQuery))
        .toList();
  }

  Future<void> _saveMessages(List<Message> messages) async {
    final jsonList = messages.map((m) => m.toJson()).toList();
    final jsonString = jsonEncode(jsonList);
    await _prefs!.setString(_key, jsonString);
  }
}
