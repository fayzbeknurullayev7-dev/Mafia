import 'package:flutter/material.dart';

/// Animated display that shows smooth slide/fade transition when value changes
class AnimatedDisplay extends StatelessWidget {
  final String value;

  const AnimatedDisplay({
    super.key,
    required this.value,
  });

  double get _fontSize {
    if (value.length > 10) return 36;
    if (value.length > 8) return 42;
    if (value.length > 6) return 48;
    return 56;
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 250),
      transitionBuilder: (Widget child, Animation<double> animation) {
        // Slide from bottom + fade for new value
        final slideAnimation = Tween<Offset>(
          begin: const Offset(0, 0.3),
          end: Offset.zero,
        ).animate(CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
        ));

        final fadeAnimation = Tween<double>(
          begin: 0.0,
          end: 1.0,
        ).animate(CurvedAnimation(
          parent: animation,
          curve: Curves.easeIn,
        ));

        return SlideTransition(
          position: slideAnimation,
          child: FadeTransition(
            opacity: fadeAnimation,
            child: child,
          ),
        );
      },
      child: SizedBox(
        key: ValueKey<String>(value),
        width: double.infinity,
        child: Text(
          value,
          textAlign: TextAlign.right,
          style: TextStyle(
            fontSize: _fontSize,
            fontWeight: FontWeight.w300,
            color: Colors.white,
            letterSpacing: 1.5,
            shadows: [
              Shadow(
                color: const Color(0xFF00D4FF).withOpacity(0.3),
                blurRadius: 12,
              ),
              Shadow(
                color: const Color(0xFF7B2FFF).withOpacity(0.2),
                blurRadius: 20,
              ),
            ],
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    );
  }
}
