import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../../core/backup/local_file_backup_service.dart';
import '../../../core/database/database_provider.dart';
import '../../../core/database/db_key_store.dart';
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

  Future<void> _exportBackup(AppLocalizations l10n) async {
    setState(() => _exporting = true);
    try {
      unawaited(HapticFeedback.mediumImpact());
      final backupService = LocalFileBackupService(SecureDbKeyStore());
      final docsDir = await getApplicationDocumentsDirectory();
      final target = File(
        p.join(
          docsDir.path,
          'pouchy_backup_${DateTime.now().millisecondsSinceEpoch}.pouchy',
        ),
      );

      await backupService.exportBackupToFile(target);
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

    if (!confirm) return;

    setState(() => _importing = true);
    try {
      unawaited(HapticFeedback.mediumImpact());
      final backupService = LocalFileBackupService(SecureDbKeyStore());
      final docsDir = await getApplicationDocumentsDirectory();

      final backupFiles = docsDir
          .listSync()
          .whereType<File>()
          .where((f) => f.path.endsWith('.pouchy'))
          .toList();

      if (backupFiles.isEmpty) {
        if (!mounted) return;
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(l10n.settingsImportNoFile)));
        return;
      }

      backupFiles.sort(
        (a, b) => b.lastModifiedSync().compareTo(a.lastModifiedSync()),
      );
      final latestBackup = backupFiles.first;

      await ref.read(appDatabaseProvider).close();
      final success = await backupService.importBackupFromFile(latestBackup);
      ref.invalidate(appDatabaseProvider);
      ref.invalidate(onboardingCompletedProvider);
      ref.invalidate(dashboardSnapshotProvider);
      ref.invalidate(recentTransactionsProvider);
      ref.invalidate(allTransactionsProvider);
      ref.invalidate(activeWalletsProvider);
      ref.invalidate(activeJarsProvider);

      if (!mounted) return;
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(l10n.settingsImportSuccess),
            duration: const Duration(seconds: 4),
          ),
        );
      }
    } catch (e) {
      ref.invalidate(appDatabaseProvider);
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

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final semantics = PouchySemanticColors.of(context);
    final themeMode = ref.watch(themeModeProvider);
    final locale = ref.watch(localeProvider);
    final cycleDay =
        ref.watch(dashboardSnapshotProvider).valueOrNull?.cycleStartDay ?? 1;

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
        SectionHeader(title: l10n.settingsBackupSectionTitle),
        const SizedBox(height: 6),
        PouchyStaggeredReveal(
          index: 3,
          child: Card(
            child: Column(
              children: [
                ListTile(
                  leading: Icon(
                    Icons.upload_file_outlined,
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
                  onTap: _exporting ? null : () => _exportBackup(l10n),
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
