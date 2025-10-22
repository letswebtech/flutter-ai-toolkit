# Flutter AI Toolkit Example

This example demonstrates how to use the Flutter AI Toolkit package with multiple AI providers and features.

## Features Demonstrated

1. **OpenAI Integration** - Chat with GPT models
2. **Anthropic (Claude) Integration** - Chat with Claude models
3. **Google AI (Gemini) Integration** - Chat with Gemini models
4. **xAI (Grok) Integration** - Chat with Grok models
5. **Tool/Function Calling** - AI agent with calculator and datetime tools

## Running the Example

### Prerequisites

You'll need at least one API key from:
- [OpenAI API Key](https://platform.openai.com/api-keys)
- [Anthropic API Key](https://console.anthropic.com/)
- [Google AI API Key](https://makersuite.google.com/app/apikey)
- [xAI (Grok) API Key](https://x.ai/api)

### Steps

1. Navigate to the example directory:
```bash
cd example
```

2. Install dependencies:
```bash
flutter pub get
```

3. Run the app:
```bash
flutter run
```

4. When you select a chat provider, you'll be prompted to enter your API key. The key is only stored in memory and is not persisted.

## Example Structure

The example includes:

- **HomeScreen**: Main menu with all available examples
- **ChatScreen**: Demonstrates basic chat with different AI providers
- **ToolsExampleScreen**: Shows how to add tools to your AI agent

## Try These Prompts

### Basic Chat
- "Tell me a short story about a robot"
- "Explain quantum computing in simple terms"
- "Write a haiku about programming"

### With Tools (Tools Example)
- "What is 25 * 47?" (uses Calculator tool)
- "What time is it?" (uses DateTime tool)
- "Calculate 123 + 456 and tell me what day it is" (uses both tools)

## Code Examples

### Creating a Basic Agent

```dart
final agent = AIAgent(
  provider: OpenAIProvider(
    config: OpenAIConfig(
      apiKey: 'your-api-key',
      model: 'gpt-4',
    ),
  ),
  memoryManager: ConversationMemory(maxMessages: 50),
);
```

### Adding Tools to an Agent

```dart
agent.addTool(CalculatorTool());
agent.addTool(DateTimeTool());
```

### Using the Chat UI

```dart
ChatView(
  agent: agent,
  title: 'AI Assistant',
)
```

## Customization

You can customize the example by:
- Changing the AI models in the provider configurations
- Modifying the system prompts
- Adding your own custom tools
- Adjusting memory settings
- Customizing the UI theme

## Learn More

See the [main package README](../README.md) for full documentation.
