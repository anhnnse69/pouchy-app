import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/privacy_provider.dart';
import '../utils/money_format.dart';

/// Shared motion tokens following `make-interfaces-feel-better` & `emil-design`
/// timing/easing principles (fast ease-out, <= 260ms, reduced-motion safe).
abstract final class PouchyMotion {
  static const Duration fast = Duration(milliseconds: 140);
  static const Duration standard = Duration(milliseconds: 220);
  static const Duration morph = Duration(milliseconds: 250);
  static const Duration progress = Duration(milliseconds: 260);
  static const Curve easeOut = Curves.easeOutCubic;

  /// Returns [Duration.zero] when the user has reduced motion enabled.
  static Duration resolve(BuildContext context, Duration duration) {
    return MediaQuery.disableAnimationsOf(context) ? Duration.zero : duration;
  }
}

/// Subtle tactile press-scale feedback (`0.96–0.98` over `140ms`, `easeOutCubic`)
/// for occasional CTAs, preset `+` buttons, and selection cards.
class PouchyPressable extends StatefulWidget {
  const PouchyPressable({
    super.key,
    required this.child,
    this.enabled = true,
    this.pressedScale = 0.97,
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

/// Gentle staggered reveal (`45ms * index`, `12dp` upward slide + fade) for
/// card groups on screen entrance. Renders immediately under reduced motion.
class PouchyStaggeredReveal extends StatefulWidget {
  const PouchyStaggeredReveal({
    super.key,
    required this.index,
    required this.child,
  });

  final int index;
  final Widget child;

  @override
  State<PouchyStaggeredReveal> createState() => _PouchyStaggeredRevealState();
}

class _PouchyStaggeredRevealState extends State<PouchyStaggeredReveal> {
  bool _visible = false;

  @override
  void initState() {
    super.initState();
    final delayMs = (widget.index * 45).clamp(0, 225);
    if (delayMs == 0) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) setState(() => _visible = true);
      });
    } else {
      Future<void>.delayed(Duration(milliseconds: delayMs), () {
        if (mounted) setState(() => _visible = true);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final duration = PouchyMotion.resolve(context, PouchyMotion.standard);
    if (duration == Duration.zero) return widget.child;

    return AnimatedOpacity(
      opacity: _visible ? 1 : 0,
      duration: duration,
      curve: PouchyMotion.easeOut,
      child: AnimatedSlide(
        offset: _visible ? Offset.zero : const Offset(0, 0.05),
        duration: duration,
        curve: PouchyMotion.easeOut,
        child: widget.child,
      ),
    );
  }
}

/// Animated rolling-digit monetary counter using `int` VND formatting with
/// `FontFeature.tabularFigures()` and automatic Privacy Mode masking.
class PouchyRollingAmount extends ConsumerWidget {
  const PouchyRollingAmount(
    this.amount, {
    super.key,
    this.style,
    this.textAlign,
  });

  final int amount;
  final TextStyle? style;
  final TextAlign? textAlign;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isPrivate = ref.watch(privacyModeProvider);
    final effectiveStyle = (style ?? Theme.of(context).textTheme.displaySmall)
        ?.copyWith(fontFeatures: const [FontFeature.tabularFigures()]);
    final duration = PouchyMotion.resolve(context, PouchyMotion.progress);

    if (isPrivate) {
      return Text(
        MoneyFormat.maskedVnd,
        style: effectiveStyle,
        textAlign: textAlign,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      );
    }

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(end: amount.toDouble()),
      duration: duration,
      curve: PouchyMotion.easeOut,
      builder: (context, animatedValue, _) {
        return Text(
          MoneyFormat.formatVnd(animatedValue.round()),
          style: effectiveStyle,
          textAlign: textAlign,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        );
      },
    );
  }
}

/// Soft pill-style segmented switcher synced to Pouchy's Warm Organic theme.
class PouchyPillSwitcher<T> extends StatelessWidget {
  const PouchyPillSwitcher({
    super.key,
    required this.items,
    required this.selected,
    required this.onChanged,
  });

  final List<({T value, String label, IconData? icon})> items;
  final T selected;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final duration = PouchyMotion.resolve(context, PouchyMotion.standard);

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        children: [
          for (final item in items)
            Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () {
                  if (item.value != selected) {
                    HapticFeedback.selectionClick();
                    onChanged(item.value);
                  }
                },
                child: AnimatedContainer(
                  duration: duration,
                  curve: PouchyMotion.easeOut,
                  constraints: const BoxConstraints(minHeight: 44),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: item.value == selected
                        ? scheme.primary
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Center(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (item.icon != null) ...[
                            Icon(
                              item.icon,
                              size: 16,
                              color: item.value == selected
                                  ? scheme.onPrimary
                                  : scheme.onSurfaceVariant,
                            ),
                            const SizedBox(width: 5),
                          ],
                          Text(
                            item.label,
                            maxLines: 1,
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: item.value == selected
                                  ? scheme.onPrimary
                                  : scheme.onSurfaceVariant,
                              fontWeight: item.value == selected
                                  ? FontWeight.w700
                                  : FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
