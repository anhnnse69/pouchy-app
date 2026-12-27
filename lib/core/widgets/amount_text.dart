import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/privacy_provider.dart';
import '../utils/money_format.dart';

/// Displays an `int` monetary amount with tabular figures and automatic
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

    return Text(
      isPrivate ? MoneyFormat.maskedVnd : MoneyFormat.formatVnd(amount),
      style: effectiveStyle,
      textAlign: textAlign,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
  }
}
