import 'package:flutter/material.dart';

import '../theme/pouchy_semantic_colors.dart';
import 'pouchy_motion.dart';

/// Soft tonal selection card (`24dp` outer radius = `12dp` pad + `12dp` inner
/// concentric radius) with smooth highlight and tactile press scale.
class PouchySelectionCard extends StatelessWidget {
  const PouchySelectionCard({
    super.key,
    required this.selected,
    required this.onTap,
    required this.child,
    this.margin = const EdgeInsets.only(bottom: 12),
    this.padding = const EdgeInsets.all(14),
  });

  final bool selected;
  final VoidCallback onTap;
  final Widget child;
  final EdgeInsetsGeometry margin;
  final EdgeInsetsGeometry padding;

  static const double outerRadius = 24;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final semantics = PouchySemanticColors.of(context);
    final isLight = theme.brightness == Brightness.light;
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
                ? semantics.mintPanel.withValues(alpha: isLight ? 0.42 : 0.72)
                : scheme.surfaceContainerLowest,
            borderRadius: radius,
            border: selected
                ? Border.all(color: scheme.primary, width: 2)
                : null,
            boxShadow: isLight
                ? [
                    BoxShadow(
                      color: semantics.cardShadow,
                      blurRadius: 14,
                      offset: const Offset(0, 5),
                    ),
                  ]
                : null,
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
