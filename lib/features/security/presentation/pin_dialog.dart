import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../l10n/app_localizations.dart';
import '../domain/pin_hasher.dart';

/// 6-digit numeric PIN dialog used for setting up, resetting, or verifying
/// the user's app lock PIN (PRD H-10).
class PinInputDialog extends StatefulWidget {
  const PinInputDialog({
    super.key,
    required this.title,
    required this.requireConfirmation,
  });

  final String title;
  final bool requireConfirmation;

  @override
  State<PinInputDialog> createState() => _PinInputDialogState();
}

class _PinInputDialogState extends State<PinInputDialog> {
  final _formKey = GlobalKey<FormState>();
  final _pinController = TextEditingController();
  final _confirmController = TextEditingController();

  @override
  void dispose() {
    _pinController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.pop(context, _pinController.text);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AlertDialog(
      title: Text(widget.title),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _pinController,
              obscureText: true,
              autofocus: true,
              maxLength: 6,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: InputDecoration(labelText: l10n.securityPinHint),
              validator: (v) => PinHasher.isValidPin(v ?? '')
                  ? null
                  : l10n.securityPinInvalid,
            ),
            if (widget.requireConfirmation) ...[
              const SizedBox(height: 8),
              TextFormField(
                controller: _confirmController,
                obscureText: true,
                maxLength: 6,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: InputDecoration(
                  labelText: l10n.securityPinConfirmHint,
                ),
                validator: (v) =>
                    v != _pinController.text ? l10n.securityPinMismatch : null,
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancelAction),
        ),
        FilledButton(onPressed: _submit, child: Text(l10n.confirmAction)),
      ],
    );
  }
}
