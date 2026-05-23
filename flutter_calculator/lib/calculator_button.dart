import 'package:flutter/material.dart';

enum ButtonType { number, operator, function, equals }

class CalculatorButton extends StatefulWidget {
  final String label;
  final ButtonType type;
  final VoidCallback onPressed;

  const CalculatorButton({
    super.key,
    required this.label,
    required this.type,
    required this.onPressed,
  });

  @override
  State<CalculatorButton> createState() => _CalculatorButtonState();
}

class _CalculatorButtonState extends State<CalculatorButton>
    with SingleTickerProviderStateMixin {
  bool _isPressed = false;

  // Colors based on button type
  Color get _baseColor {
    switch (widget.type) {
      case ButtonType.number:
        return const Color(0xFF1C2137);
      case ButtonType.operator:
        return const Color(0xFF2D1B69);
      case ButtonType.function:
        return const Color(0xFF0D2137);
      case ButtonType.equals:
        return const Color(0xFF00897B);
    }
  }

  Color get _pressedColor {
    switch (widget.type) {
      case ButtonType.number:
        return const Color(0xFF141829);
      case ButtonType.operator:
        return const Color(0xFF1F1250);
      case ButtonType.function:
        return const Color(0xFF081829);
      case ButtonType.equals:
        return const Color(0xFF00695C);
    }
  }

  Color get _textColor {
    switch (widget.type) {
      case ButtonType.number:
        return const Color(0xFFE0E0E0);
      case ButtonType.operator:
        return const Color(0xFF7B2FFF);
      case ButtonType.function:
        return const Color(0xFF00D4FF);
      case ButtonType.equals:
        return Colors.white;
    }
  }

  Color get _glowColor {
    switch (widget.type) {
      case ButtonType.number:
        return const Color(0xFF3D4567).withOpacity(0.3);
      case ButtonType.operator:
        return const Color(0xFF7B2FFF).withOpacity(0.4);
      case ButtonType.function:
        return const Color(0xFF00D4FF).withOpacity(0.3);
      case ButtonType.equals:
        return const Color(0xFF00D4FF).withOpacity(0.5);
    }
  }

  Color get _borderColor {
    switch (widget.type) {
      case ButtonType.number:
        return const Color(0xFF2A3050).withOpacity(0.6);
      case ButtonType.operator:
        return const Color(0xFF7B2FFF).withOpacity(0.3);
      case ButtonType.function:
        return const Color(0xFF00D4FF).withOpacity(0.2);
      case ButtonType.equals:
        return const Color(0xFF00D4FF).withOpacity(0.4);
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) {
        setState(() => _isPressed = true);
      },
      onTapUp: (_) {
        setState(() => _isPressed = false);
        widget.onPressed();
      },
      onTapCancel: () {
        setState(() => _isPressed = false);
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 100),
        curve: Curves.easeInOut,
        decoration: BoxDecoration(
          color: _isPressed ? _pressedColor : _baseColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: _isPressed
                ? _borderColor.withOpacity(0.8)
                : _borderColor,
            width: 1.5,
          ),
          boxShadow: _isPressed
              ? [
                  // Pressed state - minimal shadow, button appears sunken
                  BoxShadow(
                    color: Colors.black.withOpacity(0.4),
                    offset: const Offset(0, 1),
                    blurRadius: 2,
                    spreadRadius: 0,
                  ),
                  // Inner glow when pressed
                  BoxShadow(
                    color: _glowColor.withOpacity(0.1),
                    offset: const Offset(0, 0),
                    blurRadius: 1,
                    spreadRadius: -1,
                  ),
                ]
              : [
                  // Normal state - 3D elevation effect
                  // Bottom shadow for depth
                  BoxShadow(
                    color: Colors.black.withOpacity(0.5),
                    offset: const Offset(0, 6),
                    blurRadius: 10,
                    spreadRadius: -2,
                  ),
                  // Subtle colored glow
                  BoxShadow(
                    color: _glowColor,
                    offset: const Offset(0, 2),
                    blurRadius: 12,
                    spreadRadius: -4,
                  ),
                  // Top highlight for 3D effect
                  BoxShadow(
                    color: Colors.white.withOpacity(0.05),
                    offset: const Offset(0, -1),
                    blurRadius: 1,
                    spreadRadius: 0,
                  ),
                ],
        ),
        // Translate Y to simulate physical press depth
        transform: Matrix4.translationValues(
          0,
          _isPressed ? 4.0 : 0.0,
          0,
        ),
        child: Center(
          child: AnimatedDefaultTextStyle(
            duration: const Duration(milliseconds: 100),
            style: TextStyle(
              fontSize: widget.type == ButtonType.operator ? 28 : 24,
              fontWeight: FontWeight.w600,
              color: _isPressed
                  ? _textColor.withOpacity(0.7)
                  : _textColor,
              shadows: _isPressed
                  ? []
                  : [
                      Shadow(
                        color: _glowColor,
                        blurRadius: 8,
                      ),
                    ],
            ),
            child: Text(widget.label),
          ),
        ),
      ),
    );
  }
}
