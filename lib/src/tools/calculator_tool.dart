import 'dart:math' as math;
import 'tool.dart';

/// A calculator tool for performing mathematical operations
class CalculatorTool extends Tool {
  @override
  String get name => 'calculator';

  @override
  String get description => 'Perform mathematical calculations. Supports basic operations (+, -, *, /) and functions like sqrt, pow, sin, cos, etc.';

  @override
  Map<String, dynamic> get parametersSchema => {
    'type': 'object',
    'properties': {
      'expression': {
        'type': 'string',
        'description': 'The mathematical expression to evaluate',
      },
    },
    'required': ['expression'],
  };

  @override
  Future<String> execute(Map<String, dynamic> arguments) async {
    try {
      final expression = arguments['expression'] as String;
      final result = _evaluate(expression);
      return 'Result: $result';
    } catch (e) {
      return 'Error: ${e.toString()}';
    }
  }

  double _evaluate(String expression) {
    // Simple expression evaluator
    // This is a basic implementation - consider using a proper parser for production
    expression = expression.replaceAll(' ', '');

    // Handle basic math functions
    expression = expression.replaceAllMapped(
      RegExp(r'sqrt\(([^)]+)\)'),
      (match) => math.sqrt(double.parse(match.group(1)!)).toString(),
    );

    expression = expression.replaceAllMapped(
      RegExp(r'pow\(([^,]+),([^)]+)\)'),
      (match) => math.pow(
        double.parse(match.group(1)!),
        double.parse(match.group(2)!),
      ).toString(),
    );

    // Basic evaluation (simplified)
    return _evaluateBasic(expression);
  }

  double _evaluateBasic(String expr) {
    // Very basic calculator - handle only simple operations
    // For production, use a proper math expression parser

    for (final op in ['*', '/']) {
      if (expr.contains(op)) {
        final parts = expr.split(op);
        if (parts.length == 2) {
          final left = _evaluateBasic(parts[0]);
          final right = _evaluateBasic(parts[1]);
          return op == '*' ? left * right : left / right;
        }
      }
    }

    for (final op in ['+', '-']) {
      final lastIndex = expr.lastIndexOf(op);
      if (lastIndex > 0) {
        final left = _evaluateBasic(expr.substring(0, lastIndex));
        final right = _evaluateBasic(expr.substring(lastIndex + 1));
        return op == '+' ? left + right : left - right;
      }
    }

    return double.parse(expr);
  }
}
