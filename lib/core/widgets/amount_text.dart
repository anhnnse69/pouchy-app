import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/privacy_provider.dart';
import '../utils/money_format.dart';
import 'pouchy_motion.dart';

/// Displays an `int` monetary amount with tabular figures and smooth
/// Privacy Mode masking (`•••••• đ`).
class AmountText extends ConsumerWidget {
  const AmountText(this.amount, {super.key, this.style, this.textAlign});

  final int amount;
  final TextStyle? style;
  final TextAlign? textAlign;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isPrivate = ref.watch(privacyModeProvider);
    final effectiveStyle = (style ?? Theme.of(context).textTheme.bodyLarge)
        ?.copyWith(fontFeatures: const [FontFeature.tabularFigures()]);
    final displayText = isPrivate
        ? MoneyFormat.maskedVnd
        : MoneyFormat.formatVnd(amount);
    final duration = PouchyMotion.resolve(context, PouchyMotion.fast);

    final textWidget = Text(
      displayText,
      key: ValueKey(isPrivate),
      style: effectiveStyle,
      textAlign: textAlign,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );

    if (duration == Duration.zero) {
      return textWidget;
    }

    return AnimatedSwitcher(
      duration: duration,
      switchInCurve: PouchyMotion.easeOut,
      switchOutCurve: PouchyMotion.easeOut,
      child: textWidget,
    );
  }
}
