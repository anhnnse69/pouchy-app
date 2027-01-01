import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Ultra-lightweight warm paper grain texture overlay (`~0.025` opacity in
/// Light Mode). Uses `IgnorePointer` + `RepaintBoundary` for zero hit-test
/// interference and zero frame cost during scrolling.
class PaperGrainOverlay extends StatelessWidget {
  const PaperGrainOverlay({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    if (isDark) return child;

    return Stack(
      fit: StackFit.expand,
      children: [
        child,
        const IgnorePointer(
          child: RepaintBoundary(
            child: CustomPaint(painter: _PaperGrainPainter()),
          ),
        ),
      ],
    );
  }
}

class _PaperGrainPainter extends CustomPainter {
  const _PaperGrainPainter();

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final rng = math.Random(42);
    final warmInk = Paint()
      ..color = const Color(0xFF254043).withValues(alpha: 0.025);
    final warmHighlight = Paint()
      ..color = const Color(0xFFFFFDF8).withValues(alpha: 0.03);

    // Sparse deterministic speckles distributed across the canvas.
    const dotCount = 260;
    for (var i = 0; i < dotCount; i++) {
      final dx = rng.nextDouble() * size.width;
      final dy = rng.nextDouble() * size.height;
      final radius = 0.6 + rng.nextDouble() * 0.9;
      canvas.drawCircle(
        Offset(dx, dy),
        radius,
        i.isEven ? warmInk : warmHighlight,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _PaperGrainPainter oldDelegate) => false;
}
