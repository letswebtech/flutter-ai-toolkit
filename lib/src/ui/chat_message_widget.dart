import 'package:flutter/material.dart';
import '../core/message.dart';

/// Widget for displaying a single chat message
class ChatMessageWidget extends StatelessWidget {
  final Message message;
  final Color? userColor;
  final Color? assistantColor;
  final Color? systemColor;
  final TextStyle? textStyle;
  final EdgeInsets? padding;
  final BorderRadius? borderRadius;

  const ChatMessageWidget({
    super.key,
    required this.message,
    this.userColor,
    this.assistantColor,
    this.systemColor,
    this.textStyle,
    this.padding,
    this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isUser = message.role == MessageRole.user;
    final isSystem = message.role == MessageRole.system;

    Color backgroundColor;
    Alignment alignment;

    if (isSystem) {
      backgroundColor = systemColor ?? Colors.grey.shade300;
      alignment = Alignment.center;
    } else if (isUser) {
      backgroundColor = userColor ?? theme.primaryColor;
      alignment = Alignment.centerRight;
    } else {
      backgroundColor = assistantColor ?? Colors.grey.shade200;
      alignment = Alignment.centerLeft;
    }

    return Align(
      alignment: alignment,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
        padding: padding ?? const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: borderRadius ?? BorderRadius.circular(12),
        ),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.75,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (isSystem)
              Text(
                'System',
                style: TextStyle(
                  fontSize: 10,
                  color: Colors.grey.shade600,
                  fontWeight: FontWeight.bold,
                ),
              ),
            Text(
              message.content,
              style: textStyle ??
                  TextStyle(
                    color: isUser ? Colors.white : Colors.black87,
                  ),
            ),
            if (message.timestamp != DateTime.fromMicrosecondsSinceEpoch(0))
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  _formatTime(message.timestamp),
                  style: TextStyle(
                    fontSize: 10,
                    color: isUser ? Colors.white70 : Colors.grey.shade600,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  String _formatTime(DateTime timestamp) {
    final hour = timestamp.hour.toString().padLeft(2, '0');
    final minute = timestamp.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }
}
