import 'dart:math' as math;
import 'package:flutter/foundation.dart';
import 'package:math_expressions/math_expressions.dart';

enum CalculatorMode { basic, scientific, programmer }

enum AngleMode { degrees, radians }

class CalculatorProvider extends ChangeNotifier {
  String _expression = '';
  String _result = '0';
  CalculatorMode _mode = CalculatorMode.basic;
  AngleMode _angleMode = AngleMode.degrees;
  double _memory = 0;
  bool _hasMemory = false;

  String get expression => _expression;
  String get result => _result;
  CalculatorMode get mode => _mode;
  AngleMode get angleMode => _angleMode;
  double get memory => _memory;
  bool get hasMemory => _hasMemory;


  void addToExpression(String value) {
    final Map<String, String> symbolMap = {
      '×': '*',
      '÷': '/',
      'π': 'pi',
    };
    _expression += symbolMap[value] ?? value;
    notifyListeners();
  }

  void calculate() {
    if (_expression.isEmpty) return;
    try {
      String expr = _prepareExpression(_expression);

      final Parser parser = Parser();
      final Expression exp = parser.parse(expr);
      final ContextModel cm = ContextModel();

      cm.bindVariable(Variable('pi'), Number(math.pi));
      cm.bindVariable(Variable('e'), Number(math.e));

      double resultValue = exp.evaluate(EvaluationType.REAL, cm);

      _result = _formatResult(resultValue);
      _expression = _result;
    } catch (e) {
      _result = 'Error';
      _expression = '';
    }
    notifyListeners();
  }

  /// Converts the display expression into a math_expressions-compatible string.
  String _prepareExpression(String expr) {
    return expr
        .replaceAll('×', '*')
        .replaceAll('÷', '/')
        .replaceAll('π', 'pi')
        .replaceAllMapped(RegExp(r'(\d)(pi|\()'), (m) => '${m[1]}*${m[2]}')
        .replaceAllMapped(RegExp(r'(pi)(\d)'), (m) => '${m[1]}*${m[2]}')
        .replaceAllMapped(
          RegExp(r'(sin|cos|tan)\(([^)]+)\)'),
          (m) {
            if (_angleMode == AngleMode.degrees) {
              return '${m[1]}(${m[2]}*pi/180)';
            }
            return m[0]!;
          },
        )
        .replaceAll('sqrt(', 'sqrt(')
        .replaceAll('^2', '^2')
        .replaceAllMapped(RegExp(r'(\d+)!'), (m) => 'fact(${m[1]})');
  }

  String _formatResult(double value) {
    if (value.isNaN) return 'Error';
    if (value.isInfinite) return value > 0 ? '∞' : '-∞';
    if (value == value.truncateToDouble() && value.abs() < 1e15) {
      return value.toInt().toString();
    }
    String s = value.toStringAsPrecision(10);
    if (s.contains('.')) {
      s = s.replaceAll(RegExp(r'0+$'), '').replaceAll(RegExp(r'\.$'), '');
    }
    return s;
  }

  void clear() {
    _expression = '';
    _result = '0';
    notifyListeners();
  }

  void clearEntry() {
    if (_expression.isNotEmpty) {
      // Remove last token intelligently
      final suffixes = ['sin(', 'cos(', 'tan(', 'asin(', 'acos(', 'atan(',
                        'ln(', 'log(', 'sqrt(', '^2', '^3', '*pi', 'pi'];
      bool removed = false;
      for (final s in suffixes) {
        if (_expression.endsWith(s)) {
          _expression = _expression.substring(0, _expression.length - s.length);
          removed = true;
          break;
        }
      }
      if (!removed) {
        _expression = _expression.substring(0, _expression.length - 1);
      }
      notifyListeners();
    }
  }

  void toggleSign() {
    if (_result != '0' && _result != 'Error') {
      _result = _result.startsWith('-') ? _result.substring(1) : '-$_result';
      _expression = _result;
      notifyListeners();
    }
  }

  void addPercentage() {
    try {
      final value = double.parse(_result);
      _result = _formatResult(value / 100);
      _expression = _result;
      notifyListeners();
    } catch (_) {}
  }

  void addScientificFunction(String function) {
    switch (function) {
      case 'sin':
      case 'cos':
      case 'tan':
      case 'asin':
      case 'acos':
      case 'atan':
        _expression += '$function(';
        break;
      case 'ln':
        _expression += 'ln(';
        break;
      case 'log':
        _expression += 'log(';
        break;
      case 'log₂':
        _expression += 'log2(';
        break;
      case 'x²':
        _expression += '^2';
        break;
      case 'x³':
        _expression += '^3';
        break;
      case '√':
        _expression += 'sqrt(';
        break;
      case '∛':
        _expression += '^(1/3)';
        break;
      case 'xʸ':
        _expression += '^';
        break;
      case 'π':
        _expression += 'pi';
        break;
      case 'e':
        _expression += 'e';
        break;
      case '(':
      case ')':
        _expression += function;
        break;
      case '!':
        _expression += '!';
        break;
    }
    notifyListeners();
  }

  void toggleMode(CalculatorMode mode) {
    _mode = mode;
    notifyListeners();
  }

  void toggleAngleMode() {
    _angleMode = _angleMode == AngleMode.degrees
        ? AngleMode.radians
        : AngleMode.degrees;
    notifyListeners();
  }
  void memoryAdd() {
    try {
      _memory += double.parse(_result);
      _hasMemory = true;
      notifyListeners();
    } catch (_) {}
  }

  void memorySubtract() {
    try {
      _memory -= double.parse(_result);
      _hasMemory = true;
      notifyListeners();
    } catch (_) {}
  }

  void memoryRecall() {
    _expression = _memory.toString();
    _result = _formatResult(_memory);
    notifyListeners();
  }

  void memoryClear() {
    _memory = 0;
    _hasMemory = false;
    notifyListeners();
  }
}