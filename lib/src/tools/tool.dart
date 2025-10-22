/// Base class for tools that can be used by AI agents
abstract class Tool {
  /// Name of the tool
  String get name;

  /// Description of what the tool does
  String get description;

  /// JSON schema for the tool's parameters
  Map<String, dynamic> get parametersSchema;

  /// Execute the tool with given arguments
  Future<String> execute(Map<String, dynamic> arguments);

  /// Validate the arguments before execution
  bool validateArguments(Map<String, dynamic> arguments) {
    return true; // Override in subclasses for validation
  }

  /// Convert tool to JSON format for API
  Map<String, dynamic> toJson() {
    return {
      'type': 'function',
      'function': {
        'name': name,
        'description': description,
        'parameters': parametersSchema,
      },
    };
  }
}
