import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'calculator_brain.dart';
import 'calculator_button.dart';
import 'animated_display.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
    ),
  );
  runApp(const CalculatorApp());
}

class CalculatorApp extends StatelessWidget {
  const CalculatorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '3D Calculator',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF0A0E21),
      ),
      home: const CalculatorHome(),
    );
  }
}

class CalculatorHome extends StatefulWidget {
  const CalculatorHome({super.key});

  @override
  State<CalculatorHome> createState() => _CalculatorHomeState();
}

class _CalculatorHomeState extends State<CalculatorHome> {
  final CalculatorBrain _brain = CalculatorBrain();
  String _display = '0';
  String _expression = '';

  void _onButtonPressed(String value) {
    HapticFeedback.lightImpact();
    setState(() {
      switch (value) {
        case 'C':
          _brain.clear();
          _display = '0';
          _expression = '';
          break;
        case '⌫':
          _brain.deleteLast();
          _display = _brain.currentInput.isEmpty ? '0' : _brain.currentInput;
          _expression = _brain.expressionString;
          break;
        case '=':
          final result = _brain.calculate();
          _display = result;
          _expression = _brain.expressionString;
          break;
        case '+':
        case '-':
        case '×':
        case '÷':
        case '%':
          _brain.setOperator(value);
          _expression = _brain.expressionString;
          _display = _brain.currentInput.isEmpty ? '0' : _brain.currentInput;
          break;
        case '±':
          _brain.toggleSign();
          _display = _brain.currentInput;
          break;
        case '.':
          _brain.addDecimal();
          _display = _brain.currentInput;
          break;
        default:
          _brain.addDigit(value);
          _display = _brain.currentInput;
          _expression = _brain.expressionString;
          break;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Display area
            Expanded(
              flex: 2,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      const Color(0xFF0A0E21),
                      const Color(0xFF1A1F38),
                    ],
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    // Expression line
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 200),
                      child: Text(
                        _expression,
                        key: ValueKey<String>(_expression),
                        style: const TextStyle(
                          fontSize: 18,
                          color: Color(0xFF6C7293),
                          fontWeight: FontWeight.w300,
                        ),
                        textAlign: TextAlign.right,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(height: 12),
                    // Main display with animated transition
                    AnimatedDisplay(
                      value: _display,
                    ),
                  ],
                ),
              ),
            ),
            // Neon separator line
            Container(
              height: 2,
              margin: const EdgeInsets.symmetric(horizontal: 20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.transparent,
                    const Color(0xFF00D4FF).withOpacity(0.8),
                    const Color(0xFF7B2FFF).withOpacity(0.8),
                    Colors.transparent,
                  ],
                ),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF00D4FF).withOpacity(0.3),
                    blurRadius: 8,
                    spreadRadius: 1,
                  ),
                ],
              ),
            ),
            // Button grid
            Expanded(
              flex: 4,
              child: Container(
                padding: const EdgeInsets.all(16),
                child: _buildButtonGrid(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildButtonGrid() {
    final List<List<Map<String, dynamic>>> buttons = [
      [
        {'label': 'C', 'type': ButtonType.function},
        {'label': '⌫', 'type': ButtonType.function},
        {'label': '%', 'type': ButtonType.operator},
        {'label': '÷', 'type': ButtonType.operator},
      ],
      [
        {'label': '7', 'type': ButtonType.number},
        {'label': '8', 'type': ButtonType.number},
        {'label': '9', 'type': ButtonType.number},
        {'label': '×', 'type': ButtonType.operator},
      ],
      [
        {'label': '4', 'type': ButtonType.number},
        {'label': '5', 'type': ButtonType.number},
        {'label': '6', 'type': ButtonType.number},
        {'label': '-', 'type': ButtonType.operator},
      ],
      [
        {'label': '1', 'type': ButtonType.number},
        {'label': '2', 'type': ButtonType.number},
        {'label': '3', 'type': ButtonType.number},
        {'label': '+', 'type': ButtonType.operator},
      ],
      [
        {'label': '±', 'type': ButtonType.function},
        {'label': '0', 'type': ButtonType.number},
        {'label': '.', 'type': ButtonType.number},
        {'label': '=', 'type': ButtonType.equals},
      ],
    ];

    return Column(
      children: buttons.map((row) {
        return Expanded(
          child: Row(
            children: row.map((btn) {
              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(5),
                  child: CalculatorButton(
                    label: btn['label'] as String,
                    type: btn['type'] as ButtonType,
                    onPressed: () => _onButtonPressed(btn['label'] as String),
                  ),
                ),
              );
            }).toList(),
          ),
        );
      }).toList(),
    );
  }
}
