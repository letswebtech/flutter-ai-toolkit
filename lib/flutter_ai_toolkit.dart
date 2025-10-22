// Flutter AI Agent Tool - Main library export

// Core exports
export 'src/core/message.dart';
export 'src/core/ai_provider.dart';
export 'src/core/ai_agent.dart';

// Provider exports
export 'src/providers/openai_provider.dart';
export 'src/providers/anthropic_provider.dart';
export 'src/providers/google_provider.dart';
export 'src/providers/grok_provider.dart';
export 'src/providers/groq_provider.dart';

// Memory exports
export 'src/memory/memory_manager.dart';
export 'src/memory/conversation_memory.dart';
export 'src/memory/persistent_memory.dart';
export 'src/memory/sliding_window_memory.dart';

// Tool exports
export 'src/tools/tool.dart';
export 'src/tools/calculator_tool.dart';
export 'src/tools/datetime_tool.dart';
export 'src/tools/web_search_tool.dart';

// UI exports
export 'src/ui/chat_message_widget.dart';
export 'src/ui/chat_input_widget.dart';
export 'src/ui/chat_view.dart';
export 'src/ui/typing_indicator.dart';
