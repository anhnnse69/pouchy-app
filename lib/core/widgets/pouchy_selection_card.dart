import 'package:flutter/material.dart';

import 'pouchy_motion.dart';

/// Selectable bordered card with concentric outer radius (`20dp` = `12dp` pad
/// + `8dp` inner radius), smooth state transition, and tactile press feedback.
class PouchySelectionCard extends StatelessWidget {
  const PouchySelectionCard({
    super.key,
    required this.selected,
    required this.onTap,
    required this.child,
    this.margin = const EdgeInsets.only(bottom: 10),
    this.padding = const EdgeInsets.all(12),
  });

  final bool selected;
  final VoidCallback onTap;
  final Widget child;
  final EdgeInsetsGeometry margin;
  final EdgeInsetsGeometry padding;

  static const double outerRadius = 20;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final duration = PouchyMotion.resolve(context, PouchyMotion.standard);
    final radius = BorderRadius.circular(outerRadius);

    return PouchyPressable(
      pressedScale: 0.985,
      child: Padding(
        padding: margin,
        child: AnimatedContainer(
          duration: duration,
          curve: PouchyMotion.easeOut,
          decoration: BoxDecoration(
            color: selected
                ? colorScheme.primaryContainer.withValues(alpha: 0.38)
                : colorScheme.surfaceContainerLowest,
            borderRadius: radius,
            border: Border.all(
              color: selected
                  ? colorScheme.primary
                  : colorScheme.outlineVariant,
              width: selected ? 2 : 1,
            ),
          ),
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              onTap: onTap,
              borderRadius: radius,
              child: Padding(padding: padding, child: child),
            ),
          ),
        ),
      ),
    );
  }
}
