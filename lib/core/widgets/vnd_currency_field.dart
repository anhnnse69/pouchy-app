import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../utils/vnd_input_formatter.dart';

/// Realtime dot-formatted VND currency input using tabular figures.
class VndCurrencyField extends StatelessWidget {
  const VndCurrencyField({
    super.key,
    required this.controller,
    this.labelText,
    this.hintText = '0',
    this.autofocus = false,
    this.onChanged,
    this.validator,
  });

  final TextEditingController controller;
  final String? labelText;
  final String hintText;
  final bool autofocus;
  final ValueChanged<String>? onChanged;
  final FormFieldValidator<String>? validator;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return TextFormField(
      controller: controller,
      autofocus: autofocus,
      keyboardType: TextInputType.number,
      inputFormatters: const [VndInputFormatter()],
      style: theme.textTheme.titleLarge?.copyWith(
        fontWeight: FontWeight.w700,
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
      decoration: InputDecoration(
        labelText: labelText,
        hintText: hintText,
        suffixText: AppLocalizations.of(context)?.currencySymbolVnd ?? 'đ',
      ),
      onChanged: onChanged,
      validator: validator,
    );
  }
}

/// Reusable horizontal wrap of quick-select action chips (amounts, shortcuts).
class QuickActionChips extends StatelessWidget {
  const QuickActionChips({super.key, required this.items});

  final List<({String label, VoidCallback onPressed})> items;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final item in items)
          ActionChip(
            label: Text(item.label),
            materialTapTargetSize: MaterialTapTargetSize.padded,
            onPressed: item.onPressed,
          ),
      ],
    );
  }
}
