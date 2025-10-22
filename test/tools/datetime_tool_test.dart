import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_ai_agent_tool/flutter_ai_agent_tool.dart';

void main() {
  group('DateTimeTool', () {
    late DateTimeTool datetimeTool;

    setUp(() {
      datetimeTool = DateTimeTool();
    });

    test('has correct name and description', () {
      expect(datetimeTool.name, 'get_datetime');
      expect(datetimeTool.description.isNotEmpty, true);
    });

    test('has valid parameters schema', () {
      final schema = datetimeTool.parametersSchema;
      expect(schema['type'], 'object');
      expect(schema['properties'], isNotNull);
      expect(schema['required'], contains('format'));
    });

    test('returns ISO format datetime', () async {
      final result = await datetimeTool.execute({'format': 'iso'});
      expect(result, contains('T'));
      expect(result, contains('Z'));
    });

    test('returns date format', () async {
      final result = await datetimeTool.execute({'format': 'date'});
      expect(result, matches(RegExp(r'\d{4}-\d{2}-\d{2}')));
    });

    test('returns time format', () async {
      final result = await datetimeTool.execute({'format': 'time'});
      expect(result, matches(RegExp(r'\d{2}:\d{2}:\d{2}')));
    });

    test('returns timestamp format', () async {
      final result = await datetimeTool.execute({'format': 'timestamp'});
      final timestamp = int.tryParse(result);
      expect(timestamp, isNotNull);
      expect(timestamp! > 0, true);
    });

    test('returns full format', () async {
      final result = await datetimeTool.execute({'format': 'full'});
      expect(result.isNotEmpty, true);
    });

    test('handles errors gracefully', () async {
      final result = await datetimeTool.execute({'format': 'invalid'});
      expect(result.isNotEmpty, true);
    });
  });
}
