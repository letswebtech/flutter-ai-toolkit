import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_ai_agent_tool/flutter_ai_agent_tool.dart';

void main() {
  group('CalculatorTool', () {
    late CalculatorTool calculator;

    setUp(() {
      calculator = CalculatorTool();
    });

    test('has correct name and description', () {
      expect(calculator.name, 'calculator');
      expect(calculator.description.isNotEmpty, true);
    });

    test('has valid parameters schema', () {
      final schema = calculator.parametersSchema;
      expect(schema['type'], 'object');
      expect(schema['properties'], isNotNull);
      expect(schema['required'], contains('expression'));
    });

    test('performs basic addition', () async {
      final result = await calculator.execute({'expression': '2+3'});
      expect(result, contains('5'));
    });

    test('performs basic subtraction', () async {
      final result = await calculator.execute({'expression': '10-3'});
      expect(result, contains('7'));
    });

    test('performs basic multiplication', () async {
      final result = await calculator.execute({'expression': '4*5'});
      expect(result, contains('20'));
    });

    test('performs basic division', () async {
      final result = await calculator.execute({'expression': '15/3'});
      expect(result, contains('5'));
    });

    test('handles errors gracefully', () async {
      final result = await calculator.execute({'expression': 'invalid'});
      expect(result, contains('Error'));
    });

    test('converts to JSON format', () {
      final json = calculator.toJson();
      expect(json['type'], 'function');
      expect(json['function']['name'], 'calculator');
    });
  });
}
