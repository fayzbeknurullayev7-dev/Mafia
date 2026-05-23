/// Calculator logic engine supporting chained operations
class CalculatorBrain {
  String _currentInput = '0';
  double? _firstOperand;
  String? _operator;
  bool _shouldResetInput = false;
  final List<String> _expressionParts = [];
  bool _justCalculated = false;

  String get currentInput => _currentInput;

  String get expressionString {
    if (_expressionParts.isEmpty) return '';
    return _expressionParts.join(' ');
  }

  void clear() {
    _currentInput = '0';
    _firstOperand = null;
    _operator = null;
    _shouldResetInput = false;
    _expressionParts.clear();
    _justCalculated = false;
  }

  void addDigit(String digit) {
    if (_justCalculated) {
      // Start fresh after pressing = and then a number
      clear();
    }

    if (_shouldResetInput) {
      _currentInput = digit;
      _shouldResetInput = false;
    } else {
      if (_currentInput == '0' && digit != '0') {
        _currentInput = digit;
      } else if (_currentInput == '0' && digit == '0') {
        // Do nothing, keep single zero
      } else {
        // Limit input length
        if (_currentInput.length < 12) {
          _currentInput += digit;
        }
      }
    }
  }

  void addDecimal() {
    if (_justCalculated) {
      clear();
      _currentInput = '0.';
      return;
    }

    if (_shouldResetInput) {
      _currentInput = '0.';
      _shouldResetInput = false;
    } else if (!_currentInput.contains('.')) {
      _currentInput += '.';
    }
  }

  void toggleSign() {
    if (_currentInput == '0') return;

    if (_currentInput.startsWith('-')) {
      _currentInput = _currentInput.substring(1);
    } else {
      _currentInput = '-$_currentInput';
    }
  }

  void deleteLast() {
    if (_justCalculated) {
      clear();
      return;
    }

    if (_currentInput.length > 1) {
      _currentInput = _currentInput.substring(0, _currentInput.length - 1);
      if (_currentInput == '-') {
        _currentInput = '0';
      }
    } else {
      _currentInput = '0';
    }
  }

  void setOperator(String op) {
    _justCalculated = false;

    final currentValue = double.tryParse(_currentInput) ?? 0;

    if (_firstOperand != null && _operator != null && !_shouldResetInput) {
      // Chain calculation
      final result = _performOperation(_firstOperand!, currentValue, _operator!);
      _firstOperand = result;
      _currentInput = _formatResult(result);
      _expressionParts.clear();
      _expressionParts.add(_currentInput);
      _expressionParts.add(op);
    } else {
      _firstOperand = currentValue;
      if (_expressionParts.isEmpty || _shouldResetInput == false) {
        _expressionParts.clear();
        _expressionParts.add(_currentInput);
      }
      // Replace or add operator
      if (_expressionParts.isNotEmpty &&
          _isOperator(_expressionParts.last)) {
        _expressionParts.last = op;
      } else {
        _expressionParts.add(op);
      }
    }

    _operator = op;
    _shouldResetInput = true;
  }

  String calculate() {
    if (_firstOperand == null || _operator == null) {
      return _currentInput;
    }

    final secondOperand = double.tryParse(_currentInput) ?? 0;
    final result = _performOperation(_firstOperand!, secondOperand, _operator!);

    // Build final expression
    _expressionParts.clear();
    _expressionParts.add(_formatResult(_firstOperand!));
    _expressionParts.add(_operator!);
    _expressionParts.add(_formatResult(secondOperand));
    _expressionParts.add('=');

    _currentInput = _formatResult(result);
    _firstOperand = result;
    _operator = null;
    _shouldResetInput = true;
    _justCalculated = true;

    return _currentInput;
  }

  double _performOperation(double a, double b, String op) {
    switch (op) {
      case '+':
        return a + b;
      case '-':
        return a - b;
      case '×':
        return a * b;
      case '÷':
        if (b == 0) return double.infinity;
        return a / b;
      case '%':
        return a * b / 100;
      default:
        return b;
    }
  }

  String _formatResult(double value) {
    if (value == double.infinity || value == double.negativeInfinity) {
      return 'Error';
    }
    if (value.isNaN) {
      return 'Error';
    }

    // Remove unnecessary decimal points
    if (value == value.roundToDouble() && !value.isInfinite) {
      final intVal = value.toInt();
      final str = intVal.toString();
      if (str.length <= 12) {
        return str;
      }
      return value.toStringAsExponential(4);
    }

    String str = value.toString();
    // Limit decimal places
    if (str.contains('.') && str.split('.')[1].length > 8) {
      str = value.toStringAsFixed(8);
      // Remove trailing zeros
      str = str.replaceAll(RegExp(r'0+$'), '');
      if (str.endsWith('.')) {
        str = str.substring(0, str.length - 1);
      }
    }

    if (str.length > 12) {
      return value.toStringAsExponential(4);
    }

    return str;
  }

  bool _isOperator(String s) {
    return ['+', '-', '×', '÷', '%'].contains(s);
  }
}
