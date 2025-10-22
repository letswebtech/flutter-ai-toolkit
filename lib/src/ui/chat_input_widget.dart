import 'package:flutter/material.dart';

/// Widget for chat input with send button
class ChatInputWidget extends StatefulWidget {
  final Function(String) onSend;
  final String? hintText;
  final Widget? sendIcon;
  final Color? backgroundColor;
  final EdgeInsets? padding;
  final bool enabled;
  final int? maxLines;

  const ChatInputWidget({
    super.key,
    required this.onSend,
    this.hintText,
    this.sendIcon,
    this.backgroundColor,
    this.padding,
    this.enabled = true,
    this.maxLines = 1,
  });

  @override
  State<ChatInputWidget> createState() => _ChatInputWidgetState();
}

class _ChatInputWidgetState extends State<ChatInputWidget> {
  final TextEditingController _controller = TextEditingController();
  bool _hasText = false;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onTextChanged);
  }

  @override
  void dispose() {
    _controller.removeListener(_onTextChanged);
    _controller.dispose();
    super.dispose();
  }

  void _onTextChanged() {
    setState(() {
      _hasText = _controller.text.trim().isNotEmpty;
    });
  }

  void _handleSend() {
    if (_hasText && widget.enabled) {
      final text = _controller.text.trim();
      _controller.clear();
      widget.onSend(text);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: widget.padding ?? const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: widget.backgroundColor ?? theme.scaffoldBackgroundColor,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 4,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: _controller,
                enabled: widget.enabled,
                maxLines: widget.maxLines,
                decoration: InputDecoration(
                  hintText: widget.hintText ?? 'Type a message...',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(24),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                ),
                onSubmitted: (_) => _handleSend(),
              ),
            ),
            const SizedBox(width: 8),
            IconButton(
              icon: widget.sendIcon ?? const Icon(Icons.send),
              onPressed: _hasText && widget.enabled ? _handleSend : null,
              color: theme.primaryColor,
            ),
          ],
        ),
      ),
    );
  }
}
