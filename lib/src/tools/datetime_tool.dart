import 'tool.dart';

/// A tool for getting current date and time information
class DateTimeTool extends Tool {
  @override
  String get name => 'get_datetime';

  @override
  String get description => 'Get current date and time information in various formats';

  @override
  Map<String, dynamic> get parametersSchema => {
    'type': 'object',
    'properties': {
      'format': {
        'type': 'string',
        'enum': ['iso', 'date', 'time', 'timestamp', 'full'],
        'description': 'The format to return the datetime in',
      },
      'timezone': {
        'type': 'string',
        'description': 'Optional timezone (default: local)',
      },
    },
    'required': ['format'],
  };

  @override
  Future<String> execute(Map<String, dynamic> arguments) async {
    try {
      final format = arguments['format'] as String;
      final now = DateTime.now();

      switch (format) {
        case 'iso':
          return now.toUtc().toIso8601String();
        case 'date':
          return '${now.year}-${_pad(now.month)}-${_pad(now.day)}';
        case 'time':
          return '${_pad(now.hour)}:${_pad(now.minute)}:${_pad(now.second)}';
        case 'timestamp':
          return now.millisecondsSinceEpoch.toString();
        case 'full':
          return now.toString();
        default:
          return now.toString();
      }
    } catch (e) {
      return 'Error: ${e.toString()}';
    }
  }

  String _pad(int value) {
    return value.toString().padLeft(2, '0');
  }
}
