import 'package:flutter/material.dart';

/// Shared motion tokens following `make-interfaces-feel-better` & `emil-design`
/// timing/easing principles (fast ease-out, <= 250ms, reduced-motion safe).
abstract final class PouchyMotion {
  static const Duration fast = Duration(milliseconds: 140);
  static const Duration standard = Duration(milliseconds: 200);
  static const Duration progress = Duration(milliseconds: 240);
  static const Curve easeOut = Curves.easeOutCubic;

  /// Returns [Duration.zero] when the user has reduced motion enabled.
  static Duration resolve(BuildContext context, Duration duration) {
    return MediaQuery.disableAnimationsOf(context) ? Duration.zero : duration;
  }
}

/// Subtle tactile press-scale feedback (`0.97` over `140ms`, `easeOutCubic`)
/// for occasional CTAs and selection cards; skipped under reduced motion.
class PouchyPressable extends StatefulWidget {
  const PouchyPressable({
    super.key,
    required this.child,
    this.enabled = true,
    this.pressedScale = 0.975,
  });

  final Widget child;
  final bool enabled;
  final double pressedScale;

  @override
  State<PouchyPressable> createState() => _PouchyPressableState();
}

class _PouchyPressableState extends State<PouchyPressable> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (!widget.enabled || _pressed == value) return;
    setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final duration = PouchyMotion.resolve(context, PouchyMotion.fast);
    final scale = (_pressed && duration != Duration.zero)
        ? widget.pressedScale
        : 1.0;

    return Listener(
      onPointerDown: (_) => _setPressed(true),
      onPointerUp: (_) => _setPressed(false),
      onPointerCancel: (_) => _setPressed(false),
      child: AnimatedScale(
        scale: scale,
        duration: duration,
        curve: PouchyMotion.easeOut,
        child: widget.child,
      ),
    );
  }
}

/// Smooth, interruptible progress bar that animates value changes without
/// layout shift and degrades cleanly when reduced motion is enabled.
class PouchyAnimatedProgressBar extends StatelessWidget {
  const PouchyAnimatedProgressBar({
    super.key,
    required this.value,
    required this.color,
    required this.backgroundColor,
    this.minHeight = 6,
  });

  final double value;
  final Color color;
  final Color backgroundColor;
  final double minHeight;

  @override
  Widget build(BuildContext context) {
    final clamped = value.clamp(0.0, 1.0);
    final duration = PouchyMotion.resolve(context, PouchyMotion.progress);

    return ClipRRect(
      borderRadius: BorderRadius.circular(999),
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(end: clamped),
        duration: duration,
        curve: PouchyMotion.easeOut,
        builder: (context, animatedValue, _) {
          return LinearProgressIndicator(
            value: animatedValue,
            minHeight: minHeight,
            color: color,
            backgroundColor: backgroundColor,
          );
        },
      ),
    );
  }
}
