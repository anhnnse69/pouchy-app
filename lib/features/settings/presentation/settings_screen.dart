import 'dart:async';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/backup/backup_models.dart';
import '../../../core/database/database_provider.dart';
import '../../../core/providers/locale_provider.dart';
import '../../../core/providers/theme_mode_provider.dart';
import '../../../core/theme/pouchy_semantic_colors.dart';
import '../../../core/utils/local_date.dart';
import '../../../core/utils/money_format.dart';
import '../../../core/utils/vnd_input_formatter.dart';
import '../../../core/widgets/pouchy_avatar.dart';
import '../../../core/widgets/pouchy_motion.dart';
import '../../../core/widgets/pouchy_primary_button.dart';
import '../../../core/widgets/section_header.dart';
import '../../../core/widgets/vnd_currency_field.dart';
import '../../../l10n/app_localizations.dart';
import '../../security/presentation/pin_dialog.dart';

/// Warm Organic Paper-Craft Settings tab with scannable 1-line grouped tonal
/// cards, soft pill switchers, and a tappable Security Details sheet.
class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  bool _exporting = false;
  bool _importing = false;

  void _openSecurityDetailsSheet(AppLocalizations l10n) {
    final theme = Theme.of(context);
    showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.verified_user_outlined,
                    color: theme.colorScheme.primary,
                    size: 26,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      l10n.settingsSecuritySheetTitle,
                      style: theme.textTheme.titleLarge,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                l10n.settingsSecuritySheetBody,
                style: theme.textTheme.bodyMedium,
              ),
              const SizedBox(height: 20),
              PouchyPrimaryButton(
                label: l10n.confirmAction,
                onPressed: () => Navigator.pop(ctx),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _openEditCycleSheet(AppLocalizations l10n) async {
    final messenger = ScaffoldMessenger.of(context);
    final snapshot = ref.read(dashboardSnapshotProvider).valueOrNull;
    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _EditCycleSheet(
        initialBudget: snapshot?.cycleBudget ?? 8000000,
        initialDay: snapshot?.cycleStartDay ?? 1,
      ),
    );
    if (saved == true && mounted) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.settingsCycleSaved)));
    }
  }

  Future<String?> _askBackupPassword({
    required AppLocalizations l10n,
    required bool requireConfirmation,
  }) {
    return showDialog<String>(
      context: context,
      builder: (_) => _BackupPasswordDialog(
        title: requireConfirmation
            ? l10n.settingsBackupPasswordExportTitle
            : l10n.settingsBackupPasswordImportTitle,
        requireConfirmation: requireConfirmation,
      ),
    );
  }

  Future<void> _shareExportedFile(File file) async {
    await Share.shareXFiles([XFile(file.path)]);
  }

  Future<void> _exportEncryptedBackup(AppLocalizations l10n) async {
    final password = await _askBackupPassword(
      l10n: l10n,
      requireConfirmation: true,
    );
    if (password == null || !mounted) return;

    setState(() => _exporting = true);
    try {
      unawaited(HapticFeedback.mediumImpact());
      final service = ref.read(localFileBackupServiceProvider);
      final dir = await getTemporaryDirectory();
      final target = File(
        p.join(
          dir.path,
          'pouchy_backup_${DateTime.now().millisecondsSinceEpoch}.pouchy',
        ),
      );

      await service.exportEncryptedPouchy(
        destination: target,
        password: password,
      );
      ref.invalidate(lastBackupAtProvider);
      await _shareExportedFile(target);
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.settingsExportSuccess(target.path)),
          duration: const Duration(seconds: 4),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.settingsExportError(e.toString())),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }

  Future<void> _exportPlainJsonBackup(AppLocalizations l10n) async {
    final confirm =
        await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: Text(l10n.settingsExportJsonWarningTitle),
            content: Text(l10n.settingsExportJsonWarningBody),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: Text(l10n.cancelAction),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: Text(l10n.confirmAction),
              ),
            ],
          ),
        ) ??
        false;
    if (!confirm || !mounted) return;

    setState(() => _exporting = true);
    try {
      unawaited(HapticFeedback.mediumImpact());
      final service = ref.read(localFileBackupServiceProvider);
      final dir = await getTemporaryDirectory();
      final target = File(
        p.join(
          dir.path,
          'pouchy_backup_${DateTime.now().millisecondsSinceEpoch}.json',
        ),
      );

      await service.exportPlainJson(destination: target);
      ref.invalidate(lastBackupAtProvider);
      await _shareExportedFile(target);
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.settingsExportSuccess(target.path)),
          duration: const Duration(seconds: 4),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.settingsExportError(e.toString())),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }

  Future<void> _exportCsv(AppLocalizations l10n) async {
    setState(() => _exporting = true);
    try {
      unawaited(HapticFeedback.mediumImpact());
      final service = ref.read(localFileBackupServiceProvider);
      final dir = await getTemporaryDirectory();
      final target = File(
        p.join(
          dir.path,
          'pouchy_transactions_${DateTime.now().millisecondsSinceEpoch}.csv',
        ),
      );

      await service.exportCsv(destination: target);
      await _shareExportedFile(target);
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.settingsExportSuccess(target.path)),
          duration: const Duration(seconds: 4),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.settingsExportError(e.toString())),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }

  Future<void> _importBackup(AppLocalizations l10n) async {
    final picked = await FilePicker.platform.pickFiles(type: FileType.any);
    final pickedPath = picked?.files.single.path;
    if (pickedPath == null || !mounted) {
      if (mounted && picked != null) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(l10n.settingsImportNoFile)));
      }
      return;
    }

    final isPlainJson = pickedPath.toLowerCase().endsWith('.json');
    String? password;
    if (!isPlainJson) {
      password = await _askBackupPassword(
        l10n: l10n,
        requireConfirmation: false,
      );
      if (password == null || !mounted) return;
    }

    final confirm =
        await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: Text(l10n.settingsImportConfirmTitle),
            content: Text(l10n.settingsImportConfirmMessage),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: Text(l10n.cancelAction),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: Text(l10n.settingsImportConfirmAction),
              ),
            ],
          ),
        ) ??
        false;
    if (!confirm || !mounted) return;

    setState(() => _importing = true);
    try {
      unawaited(HapticFeedback.mediumImpact());
      final service = ref.read(localFileBackupServiceProvider);
      final source = File(pickedPath);
      if (isPlainJson) {
        await service.importPlainJson(source: source);
      } else {
        await service.importEncryptedPouchy(
          source: source,
          password: password!,
        );
      }

      ref.invalidate(onboardingCompletedProvider);
      ref.invalidate(dashboardSnapshotProvider);
      ref.invalidate(recentTransactionsProvider);
      ref.invalidate(allTransactionsProvider);
      ref.invalidate(quickPresetsProvider);
      ref.invalidate(activeWalletsProvider);
      ref.invalidate(activeCategoriesProvider);
      ref.invalidate(activeJarsProvider);
      ref.invalidate(walletBalancesProvider);
      ref.invalidate(jarBalancesProvider);
      ref.invalidate(lastBackupAtProvider);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.settingsImportSuccess),
          duration: const Duration(seconds: 4),
        ),
      );
    } on BackupException catch (e) {
      if (!mounted) return;
      final message = switch (e.code) {
        BackupErrorCode.wrongPasswordOrCorrupted =>
          l10n.settingsImportWrongPassword,
        BackupErrorCode.invalidFormat ||
        BackupErrorCode.checksumMismatch => l10n.settingsImportInvalidFormat,
        BackupErrorCode.unsupportedVersion =>
          l10n.settingsImportUnsupportedVersion,
        BackupErrorCode.emptyPassword => l10n.settingsBackupPasswordEmpty,
        BackupErrorCode.fileNotFound => l10n.settingsImportNoFile,
      };
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.settingsImportError(e.toString())),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
    } finally {
      if (mounted) setState(() => _importing = false);
    }
  }

  Future<void> _togglePinLock(AppLocalizations l10n, bool enable) async {
    final repo = ref.read(securityRepositoryProvider);
    final messenger = ScaffoldMessenger.of(context);
    if (enable) {
      final pin = await showDialog<String>(
        context: context,
        builder: (_) => PinInputDialog(
          title: l10n.securityPinSetupTitle,
          requireConfirmation: true,
        ),
      );
      if (pin == null || !mounted) return;
      await repo.setPin(pin);
      ref.invalidate(pinEnabledProvider);
      messenger.showSnackBar(SnackBar(content: Text(l10n.securityPinEnabled)));
    } else {
      final currentPin = await showDialog<String>(
        context: context,
        builder: (_) => PinInputDialog(
          title: l10n.securityPinVerifyTitle,
          requireConfirmation: false,
        ),
      );
      if (currentPin == null || !mounted) return;
      final ok = await repo.verifyPin(currentPin);
      if (!mounted) return;
      if (!ok) {
        messenger.showSnackBar(
          SnackBar(
            content: Text(l10n.securityPinWrong),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
        return;
      }
      await repo.disablePin();
      ref.invalidate(pinEnabledProvider);
      ref.invalidate(biometricsEnabledProvider);
      messenger.showSnackBar(SnackBar(content: Text(l10n.securityPinDisabled)));
    }
  }

  Future<void> _toggleBiometrics(bool enable) async {
    final repo = ref.read(securityRepositoryProvider);
    await repo.setBiometricsEnabled(enable);
    ref.invalidate(biometricsEnabledProvider);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final semantics = PouchySemanticColors.of(context);
    final themeMode = ref.watch(themeModeProvider);
    final locale = ref.watch(localeProvider);
    final cycleDay =
        ref.watch(dashboardSnapshotProvider).valueOrNull?.cycleStartDay ?? 1;
    final lastBackupAt = ref.watch(lastBackupAtProvider).valueOrNull;
    final reminder = ref.watch(backupReminderStatusProvider).valueOrNull;
    final pinEnabled = ref.watch(pinEnabledProvider).valueOrNull ?? false;
    final bioEnabled =
        ref.watch(biometricsEnabledProvider).valueOrNull ?? false;
    final lastBackupText = lastBackupAt == null
        ? l10n.settingsLastBackupNever
        : l10n.settingsLastBackupAt(
            DateFormat.yMd(
              locale.languageCode,
            ).add_Hm().format(lastBackupAt.toLocal()),
          );

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 40),
      children: [
        // Compact Privacy Badge (tap for AES-256 technical details)
        PouchyStaggeredReveal(
          index: 0,
          child: Container(
            decoration: BoxDecoration(
              color: semantics.mintPanel,
              borderRadius: BorderRadius.circular(26),
            ),
            child: ListTile(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(26),
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 8,
              ),
              onTap: () => _openSecurityDetailsSheet(l10n),
              leading: const PouchyAvatar(size: 44),
              title: Text(
                l10n.settingsSecurityTitle,
                style: theme.textTheme.titleMedium?.copyWith(
                  color: semantics.onMintPanel,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              subtitle: Text(
                l10n.settingsSecurityAction,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: semantics.onMintPanel.withValues(alpha: 0.82),
                ),
              ),
              trailing: Icon(
                Icons.info_outline_rounded,
                color: semantics.onMintPanel,
              ),
            ),
          ),
        ),

        const SizedBox(height: 20),
        SectionHeader(title: l10n.settingsAppearanceTitle),
        const SizedBox(height: 6),
        PouchyStaggeredReveal(
          index: 1,
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.settingsThemeModeLabel,
                    style: theme.textTheme.titleSmall,
                  ),
                  const SizedBox(height: 10),
                  PouchyPillSwitcher<ThemeMode>(
                    selected: themeMode,
                    items: [
                      (
                        value: ThemeMode.system,
                        label: l10n.settingsThemeSystem,
                        icon: Icons.brightness_auto_outlined,
                      ),
                      (
                        value: ThemeMode.light,
                        label: l10n.settingsThemeLight,
                        icon: Icons.light_mode_outlined,
                      ),
                      (
                        value: ThemeMode.dark,
                        label: l10n.settingsThemeDark,
                        icon: Icons.dark_mode_outlined,
                      ),
                    ],
                    onChanged: (mode) =>
                        ref.read(themeModeProvider.notifier).setThemeMode(mode),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    l10n.settingsLanguageLabel,
                    style: theme.textTheme.titleSmall,
                  ),
                  const SizedBox(height: 10),
                  PouchyPillSwitcher<String>(
                    selected: locale.languageCode,
                    items: [
                      (value: 'vi', label: l10n.languageVietnamese, icon: null),
                      (value: 'en', label: l10n.languageEnglish, icon: null),
                    ],
                    onChanged: (code) => ref
                        .read(localeProvider.notifier)
                        .setLocale(Locale(code)),
                  ),
                ],
              ),
            ),
          ),
        ),

        const SizedBox(height: 20),
        SectionHeader(title: l10n.settingsCycleSectionTitle),
        const SizedBox(height: 6),
        PouchyStaggeredReveal(
          index: 2,
          child: Card(
            child: Column(
              children: [
                ListTile(
                  leading: Icon(
                    Icons.calendar_month_outlined,
                    color: theme.colorScheme.primary,
                  ),
                  title: Text(
                    l10n.settingsEditCycleTitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        l10n.onboardingCycleDayPicked(cycleDay),
                        style: theme.textTheme.labelMedium,
                      ),
                      const SizedBox(width: 4),
                      const Icon(Icons.chevron_right_rounded),
                    ],
                  ),
                  onTap: () => _openEditCycleSheet(l10n),
                ),
                const Divider(),
                ListTile(
                  leading: Icon(
                    Icons.refresh_rounded,
                    color: theme.colorScheme.primary,
                  ),
                  title: Text(
                    l10n.settingsRerunOnboardingTitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => context.push('/onboarding'),
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 20),
        SectionHeader(
          title: l10n.settingsBackupSectionTitle,
          subtitle: lastBackupText,
        ),
        if (reminder != null && reminder.shouldRemind) ...[
          const SizedBox(height: 6),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: semantics.apricotPanel,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.notifications_active_outlined,
                  color: semantics.onApricotPanel,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    reminder.isNeverBackedUp
                        ? l10n.securityBackupReminderNever(reminder.daysElapsed)
                        : l10n.securityBackupReminderStale(
                            reminder.daysElapsed,
                          ),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: semantics.onApricotPanel,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 6),
        PouchyStaggeredReveal(
          index: 3,
          child: Card(
            child: Column(
              children: [
                SwitchListTile(
                  secondary: Icon(
                    Icons.pin_outlined,
                    color: theme.colorScheme.primary,
                  ),
                  title: Text(
                    l10n.securityAppLockTitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  value: pinEnabled,
                  onChanged: (v) => _togglePinLock(l10n, v),
                ),
                const Divider(),
                SwitchListTile(
                  secondary: Icon(
                    Icons.fingerprint_rounded,
                    color: theme.colorScheme.primary,
                  ),
                  title: Text(
                    l10n.securityBiometricsTitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  value: bioEnabled,
                  onChanged: pinEnabled ? _toggleBiometrics : null,
                ),
                const Divider(),
                ListTile(
                  leading: Icon(
                    Icons.enhanced_encryption_outlined,
                    color: theme.colorScheme.primary,
                  ),
                  title: Text(
                    l10n.settingsExportTitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  trailing: _exporting
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.chevron_right_rounded),
                  onTap: _exporting ? null : () => _exportEncryptedBackup(l10n),
                ),
                const Divider(),
                ListTile(
                  leading: Icon(
                    Icons.download_for_offline_outlined,
                    color: theme.colorScheme.primary,
                  ),
                  title: Text(
                    l10n.settingsImportTitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  trailing: _importing
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.chevron_right_rounded),
                  onTap: _importing ? null : () => _importBackup(l10n),
                ),
                const Divider(),
                ListTile(
                  leading: Icon(
                    Icons.data_object_rounded,
                    color: theme.colorScheme.primary,
                  ),
                  title: Text(
                    l10n.settingsExportJsonTitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: _exporting ? null : () => _exportPlainJsonBackup(l10n),
                ),
                const Divider(),
                ListTile(
                  leading: Icon(
                    Icons.table_chart_outlined,
                    color: theme.colorScheme.primary,
                  ),
                  title: Text(
                    l10n.settingsExportCsvTitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: _exporting ? null : () => _exportCsv(l10n),
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 28),
        Center(
          child: Column(
            children: [
              Text(
                l10n.appVersionLabel(l10n.appName, '0.1.0'),
                style: theme.textTheme.labelMedium,
              ),
              const SizedBox(height: 4),
              Text(l10n.splashTagline, style: theme.textTheme.bodySmall),
            ],
          ),
        ),
      ],
    );
  }
}

/// Stateful modal sheet so `TextEditingController` is disposed cleanly after
/// the route's exit animation completes (never while closing).
class _EditCycleSheet extends ConsumerStatefulWidget {
  const _EditCycleSheet({
    required this.initialBudget,
    required this.initialDay,
  });

  final int initialBudget;
  final int initialDay;

  @override
  ConsumerState<_EditCycleSheet> createState() => _EditCycleSheetState();
}

class _EditCycleSheetState extends ConsumerState<_EditCycleSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _budgetController;
  late int _selectedDay;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _selectedDay = widget.initialDay;
    _budgetController = TextEditingController(
      text: MoneyFormat.formatVnd(widget.initialBudget).replaceAll(' đ', ''),
    );
  }

  @override
  void dispose() {
    _budgetController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate() || _saving) return;
    setState(() => _saving = true);
    try {
      final budget = VndInputFormatter.parseDigits(_budgetController.text);
      await ref
          .read(onboardingRepositoryProvider)
          .updateCycleSettings(
            cycleBudget: budget,
            cycleStartDay: _selectedDay,
            today: LocalDate.fromDateTime(DateTime.now()),
          );
      ref.invalidate(dashboardSnapshotProvider);
      if (mounted) Navigator.pop(context, true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          4,
          20,
          MediaQuery.viewInsetsOf(context).bottom + 24,
        ),
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l10n.settingsEditCycleTitle,
                  style: theme.textTheme.titleLarge,
                ),
                const SizedBox(height: 16),
                VndCurrencyField(
                  controller: _budgetController,
                  labelText: l10n.onboardingBudgetLabel,
                  validator: (value) {
                    if (VndInputFormatter.parseDigits(value ?? '') <= 0) {
                      return l10n.validationInvalidAmount;
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                Text(
                  l10n.onboardingCycleDayMonthly(_selectedDay),
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: theme.colorScheme.primary,
                  ),
                ),
                Slider(
                  value: _selectedDay.toDouble(),
                  min: 1,
                  max: 31,
                  divisions: 30,
                  label: l10n.onboardingCycleDayPicked(_selectedDay),
                  onChanged: (v) => setState(() => _selectedDay = v.round()),
                ),
                const SizedBox(height: 16),
                PouchyPrimaryButton(
                  label: l10n.saveButton,
                  loading: _saving,
                  onPressed: _save,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Password prompt dialog for `.pouchy` E2EE backup export & import.
class _BackupPasswordDialog extends StatefulWidget {
  const _BackupPasswordDialog({
    required this.title,
    required this.requireConfirmation,
  });

  final String title;
  final bool requireConfirmation;

  @override
  State<_BackupPasswordDialog> createState() => _BackupPasswordDialogState();
}

class _BackupPasswordDialogState extends State<_BackupPasswordDialog> {
  final _formKey = GlobalKey<FormState>();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  bool _obscure = true;

  @override
  void dispose() {
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.pop(context, _passwordController.text);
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
              controller: _passwordController,
              obscureText: _obscure,
              autofocus: true,
              decoration: InputDecoration(
                labelText: l10n.settingsBackupPasswordHint,
                suffixIcon: IconButton(
                  icon: Icon(
                    _obscure
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                  ),
                  onPressed: () => setState(() => _obscure = !_obscure),
                ),
              ),
              validator: (v) => (v == null || v.isEmpty)
                  ? l10n.settingsBackupPasswordEmpty
                  : null,
            ),
            if (widget.requireConfirmation) ...[
              const SizedBox(height: 12),
              TextFormField(
                controller: _confirmController,
                obscureText: _obscure,
                decoration: InputDecoration(
                  labelText: l10n.settingsBackupPasswordConfirmHint,
                ),
                validator: (v) => v != _passwordController.text
                    ? l10n.settingsBackupPasswordMismatch
                    : null,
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
