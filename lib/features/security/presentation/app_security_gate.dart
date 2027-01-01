import 'dart:async';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/database_provider.dart';
import '../../../core/widgets/pouchy_avatar.dart';
import '../../../core/widgets/pouchy_primary_button.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/pin_hasher.dart';
import 'pin_dialog.dart';

/// Root lifecycle security wrapper providing:
/// 1. **Privacy Blur Overlay** when app is `inactive` / `paused` / `hidden`
/// 2. **6-Digit PIN + Biometric Lock Screen** on cold start & resume
/// 3. **Forgot-PIN Flow** (biometric zero-loss reset OR 2-step wipe & restore)
/// (PRD Section 1.2, H-10).
class AppSecurityGate extends ConsumerStatefulWidget {
  const AppSecurityGate({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<AppSecurityGate> createState() => _AppSecurityGateState();
}

class _AppSecurityGateState extends ConsumerState<AppSecurityGate>
    with WidgetsBindingObserver {
  final _pinController = TextEditingController();
  bool _obscuredByLifecycle = false;
  bool _locked = false;
  bool _checkingInitialLock = true;
  bool _biometricsEnabled = false;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(_syncLockState(lockIfEnabled: true));
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _pinController.dispose();
    super.dispose();
  }

  Future<void> _syncLockState({required bool lockIfEnabled}) async {
    final repo = ref.read(securityRepositoryProvider);
    final pinOn = await repo.isPinEnabled();
    final bioOn = pinOn && await repo.isBiometricsEnabled();
    if (!mounted) return;
    setState(() {
      _checkingInitialLock = false;
      _biometricsEnabled = bioOn;
      if (lockIfEnabled && pinOn) {
        _locked = true;
        _errorText = null;
        _pinController.clear();
      } else if (!pinOn) {
        _locked = false;
      }
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden) {
      if (!_obscuredByLifecycle) {
        setState(() => _obscuredByLifecycle = true);
      }
      if (state == AppLifecycleState.paused) {
        unawaited(_syncLockState(lockIfEnabled: true));
      }
    } else if (state == AppLifecycleState.resumed) {
      if (_obscuredByLifecycle) {
        setState(() => _obscuredByLifecycle = false);
      }
    }
  }

  Future<void> _verifyPin(AppLocalizations l10n) async {
    final pin = _pinController.text;
    if (!PinHasher.isValidPin(pin)) {
      setState(() => _errorText = l10n.securityPinInvalid);
      return;
    }
    final ok = await ref.read(securityRepositoryProvider).verifyPin(pin);
    if (!mounted) return;
    if (ok) {
      setState(() {
        _locked = false;
        _errorText = null;
        _pinController.clear();
      });
    } else {
      unawaited(HapticFeedback.heavyImpact());
      setState(() {
        _errorText = l10n.securityPinWrong;
        _pinController.clear();
      });
    }
  }

  Future<void> _unlockWithBiometrics(AppLocalizations l10n) async {
    final ok = await ref
        .read(securityRepositoryProvider)
        .authenticateWithBiometrics(l10n.securityUnlockBiometricReason);
    if (!mounted) return;
    if (ok) {
      setState(() {
        _locked = false;
        _errorText = null;
        _pinController.clear();
      });
    }
  }

  Future<void> _handleForgotPin(AppLocalizations l10n) async {
    final repo = ref.read(securityRepositoryProvider);
    if (_biometricsEnabled) {
      final newPin = await showDialog<String>(
        context: context,
        builder: (_) => PinInputDialog(
          title: l10n.securityPinSetupTitle,
          requireConfirmation: true,
        ),
      );
      if (newPin == null || !mounted) return;
      final ok = await repo.resetPinWithBiometrics(
        newPin: newPin,
        localizedReason: l10n.securityForgotPinBioReset,
      );
      if (ok && mounted) {
        setState(() {
          _locked = false;
          _errorText = null;
        });
      }
      return;
    }

    // 2-step confirmation to wipe local DB & reset PIN
    final confirm =
        await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: Text(l10n.securityForgotPinWipeTitle),
            content: Text(l10n.securityForgotPinWipeBody),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: Text(l10n.cancelAction),
              ),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: Theme.of(ctx).colorScheme.error,
                ),
                onPressed: () => Navigator.pop(ctx, true),
                child: Text(l10n.securityForgotPinWipeConfirm),
              ),
            ],
          ),
        ) ??
        false;
    if (!confirm || !mounted) return;

    await repo.wipeLocalDataAndResetPin(ref.read(appDatabaseProvider));
    ref.invalidate(pinEnabledProvider);
    ref.invalidate(biometricsEnabledProvider);
    ref.invalidate(onboardingCompletedProvider);
    ref.invalidate(dashboardSnapshotProvider);
    ref.invalidate(activeWalletsProvider);
    ref.invalidate(activeJarsProvider);
    ref.invalidate(recentTransactionsProvider);
    ref.invalidate(allTransactionsProvider);
    if (!mounted) return;
    setState(() {
      _locked = false;
      _biometricsEnabled = false;
      _errorText = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return Stack(
      children: [
        widget.child,
        if (_locked && !_checkingInitialLock && l10n != null)
          Positioned.fill(
            child: Material(
              color: theme.scaffoldBackgroundColor,
              child: SafeArea(
                child: Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(28),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 340),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const Center(child: PouchyAvatar(size: 76)),
                          const SizedBox(height: 16),
                          Text(
                            l10n.securityUnlockTitle,
                            style: theme.textTheme.headlineSmall,
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 20),
                          TextField(
                            controller: _pinController,
                            obscureText: true,
                            maxLength: 6,
                            keyboardType: TextInputType.number,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                            ],
                            decoration: InputDecoration(
                              labelText: l10n.securityPinHint,
                              errorText: _errorText,
                            ),
                            onSubmitted: (_) => _verifyPin(l10n),
                          ),
                          const SizedBox(height: 12),
                          PouchyPrimaryButton(
                            label: l10n.confirmAction,
                            onPressed: () => _verifyPin(l10n),
                          ),
                          if (_biometricsEnabled) ...[
                            const SizedBox(height: 10),
                            OutlinedButton.icon(
                              onPressed: () => _unlockWithBiometrics(l10n),
                              icon: const Icon(Icons.fingerprint_rounded),
                              label: Text(l10n.securityUnlockBiometricButton),
                            ),
                          ],
                          const SizedBox(height: 8),
                          TextButton(
                            onPressed: () => _handleForgotPin(l10n),
                            child: Text(l10n.securityForgotPinButton),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        if (_obscuredByLifecycle)
          Positioned.fill(
            child: ClipRect(
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
                child: ColoredBox(
                  color: theme.scaffoldBackgroundColor.withValues(alpha: 0.92),
                  child: const Center(child: PouchyAvatar(size: 88)),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
