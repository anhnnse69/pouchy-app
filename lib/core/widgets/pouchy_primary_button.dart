import 'package:flutter/material.dart';

import 'pouchy_motion.dart';

/// Standard full-width primary CTA button (>= 50dp height) with zero-shift
/// stacked loading state and subtle tactile press scale.
class PouchyPrimaryButton extends StatelessWidget {
  const PouchyPrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.loading = false,
    this.icon,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool loading;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final effectiveOnPressed = loading ? null : onPressed;

    // Stack label and spinner in the same slot so button size never shifts.
    final labelContent = Stack(
      alignment: Alignment.center,
      children: [
        Opacity(
          opacity: loading ? 0 : 1,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 20),
                const SizedBox(width: 8),
              ],
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
        if (loading)
          SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2.2,
              color: Theme.of(context).colorScheme.onPrimary,
            ),
          ),
      ],
    );

    return PouchyPressable(
      enabled: effectiveOnPressed != null,
      child: FilledButton(onPressed: effectiveOnPressed, child: labelContent),
    );
  }
}
