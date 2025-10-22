import 'package:flutter/material.dart';
import '../core/ai_agent.dart';
import '../core/message.dart';
import 'chat_message_widget.dart';
import 'chat_input_widget.dart';

/// A complete chat view widget with messages and input
class ChatView extends StatefulWidget {
  final AIAgent agent;
  final String? title;
  final Color? userColor;
  final Color? assistantColor;
  final Widget? loadingIndicator;
  final Widget? errorWidget;
  final bool showSystemMessages;

  const ChatView({
    super.key,
    required this.agent,
    this.title,
    this.userColor,
    this.assistantColor,
    this.loadingIndicator,
    this.errorWidget,
    this.showSystemMessages = false,
  });

  @override
  State<ChatView> createState() => _ChatViewState();
}

class _ChatViewState extends State<ChatView> {
  final List<Message> _messages = [];
  final ScrollController _scrollController = ScrollController();
  bool _isLoading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadMessages();
    _subscribeToMessages();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadMessages() async {
    if (widget.agent.memoryManager != null) {
      final messages = await widget.agent.memoryManager!.getMessages();
      setState(() {
        _messages.clear();
        _messages.addAll(messages);
      });
      _scrollToBottom();
    }
  }

  void _subscribeToMessages() {
    widget.agent.messageStream.listen((message) {
      setState(() {
        _messages.add(message);
        _error = null;
      });
      _scrollToBottom();
    });

    widget.agent.stateStream.listen((state) {
      setState(() {
        _isLoading = state == AIAgentState.thinking ||
            state == AIAgentState.streaming ||
            state == AIAgentState.executingTool;

        if (state == AIAgentState.error) {
          _error = 'An error occurred';
        }
      });
    });
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _handleSend(String text) async {
    setState(() {
      _error = null;
    });

    try {
      await widget.agent.chat(text);
    } catch (e) {
      setState(() {
        _error = e.toString();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        if (widget.title != null)
          AppBar(
            title: Text(widget.title!),
          ),
        Expanded(
          child: _buildMessageList(),
        ),
        if (_error != null)
          Container(
            padding: const EdgeInsets.all(8),
            color: Colors.red.shade100,
            child: Row(
              children: [
                const Icon(Icons.error, color: Colors.red),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    _error!,
                    style: const TextStyle(color: Colors.red),
                  ),
                ),
              ],
            ),
          ),
        if (_isLoading)
          Padding(
            padding: const EdgeInsets.all(8),
            child: widget.loadingIndicator ??
                Row(
                  children: [
                    SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Theme.of(context).primaryColor,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      _getLoadingText(),
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
          ),
        ChatInputWidget(
          onSend: _handleSend,
          enabled: !_isLoading,
        ),
      ],
    );
  }

  Widget _buildMessageList() {
    final displayMessages = widget.showSystemMessages
        ? _messages
        : _messages.where((m) => m.role != MessageRole.system).toList();

    if (displayMessages.isEmpty) {
      return Center(
        child: Text(
          'Start a conversation',
          style: TextStyle(
            color: Colors.grey.shade600,
            fontSize: 16,
          ),
        ),
      );
    }

    return ListView.builder(
      controller: _scrollController,
      itemCount: displayMessages.length,
      itemBuilder: (context, index) {
        final message = displayMessages[index];
        return ChatMessageWidget(
          message: message,
          userColor: widget.userColor,
          assistantColor: widget.assistantColor,
        );
      },
    );
  }

  String _getLoadingText() {
    switch (widget.agent.currentState) {
      case AIAgentState.thinking:
        return 'Thinking...';
      case AIAgentState.streaming:
        return 'Streaming response...';
      case AIAgentState.executingTool:
        return 'Executing tool...';
      default:
        return 'Processing...';
    }
  }
}
