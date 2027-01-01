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
import '../../../core/utils/local_date.dart';
import '../../../core/utils/money_format.dart';
import '../../../core/utils/vnd_input_formatter.dart';
import '../../../core/widgets/pouchy_avatar.dart';
import '../../../core/widgets/pouchy_primary_button.dart';
import '../../../core/widgets/section_header.dart';
import '../../../core/widgets/vnd_currency_field.dart';
import '../../../l10n/app_localizations.dart';

/// Settings tab managing theme/locale, cycle budget/start day, local backup
/// & restore, and on-device security disclosures.
class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  bool _exporting = false;
  bool _importing = false;

  Future<void> _openEditCycleSheet(AppLocalizations l10n) async {
    final messenger = ScaffoldMessenger.of(context);
    final snapshot = ref.read(dashboardSnapshotProvider).valueOrNull;
    final initialBudget = snapshot?.cycleBudget ?? 8000000;
    var selectedDay = snapshot?.cycleStartDay ?? 1;
    final budgetController = TextEditingController(
      text: MoneyFormat.formatVnd(initialBudget).replaceAll(' đ', ''),
    );
    final formKey = GlobalKey<FormState>();

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            final theme = Theme.of(context);
            return SafeArea(
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  20,
                  4,
                  20,
                  MediaQuery.viewInsetsOf(context).bottom + 24,
                ),
                child: Form(
                  key: formKey,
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
                        controller: budgetController,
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
                        l10n.onboardingCycleDayMonthly(selectedDay),
                        style: theme.textTheme.titleSmall?.copyWith(
                          color: theme.colorScheme.primary,
                        ),
                      ),
                      Slider(
                        value: selectedDay.toDouble(),
                        min: 1,
                        max: 31,
                        divisions: 30,
                        label: l10n.onboardingCycleDayPicked(selectedDay),
                        onChanged: (v) =>
                            setModalState(() => selectedDay = v.round()),
                      ),
                      const SizedBox(height: 16),
                      PouchyPrimaryButton(
                        label: l10n.saveButton,
                        onPressed: () async {
                          if (!formKey.currentState!.validate()) return;
                          final budget = VndInputFormatter.parseDigits(
                            budgetController.text,
                          );
                          await ref
                              .read(onboardingRepositoryProvider)
                              .updateCycleSettings(
                                cycleBudget: budget,
                                cycleStartDay: selectedDay,
                                today: LocalDate.fromDateTime(DateTime.now()),
                              );
                          ref.invalidate(dashboardSnapshotProvider);
                          if (!context.mounted) return;
                          Navigator.pop(context);
                          messenger.showSnackBar(
                            SnackBar(content: Text(l10n.settingsCycleSaved)),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );

    budgetController.dispose();
  }

  Future<void> _exportBackup(AppLocalizations l10n) async {
    setState(() => _exporting = true);
    try {
      await HapticFeedback.mediumImpact();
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
      await HapticFeedback.mediumImpact();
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

      // Close open SQLite connection before replacing the DB file, then reopen.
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
    final themeMode = ref.watch(themeModeProvider);
    final locale = ref.watch(localeProvider);
    final cycleDay =
        ref.watch(dashboardSnapshotProvider).valueOrNull?.cycleStartDay ?? 1;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
      children: [
        Card(
          color: theme.colorScheme.primaryContainer.withValues(alpha: 0.45),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                const PouchyAvatar(size: 48),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.settingsSecurityTitle,
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: theme.colorScheme.primary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        l10n.settingsSecurityDesc,
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
        SectionHeader(
          title: l10n.settingsAppearanceTitle,
          subtitle: l10n.settingsAppearanceSubtitle,
        ),
        const SizedBox(height: 8),
        Card(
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
                SegmentedButton<ThemeMode>(
                  showSelectedIcon: false,
                  segments: [
                    ButtonSegment(
                      value: ThemeMode.system,
                      label: Text(
                        l10n.settingsThemeSystem,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      icon: const Icon(Icons.brightness_auto_outlined),
                    ),
                    ButtonSegment(
                      value: ThemeMode.light,
                      label: Text(
                        l10n.settingsThemeLight,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      icon: const Icon(Icons.light_mode_outlined),
                    ),
                    ButtonSegment(
                      value: ThemeMode.dark,
                      label: Text(
                        l10n.settingsThemeDark,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      icon: const Icon(Icons.dark_mode_outlined),
                    ),
                  ],
                  selected: {themeMode},
                  onSelectionChanged: (selection) => ref
                      .read(themeModeProvider.notifier)
                      .setThemeMode(selection.first),
                ),
                const SizedBox(height: 16),
                Text(
                  l10n.settingsLanguageLabel,
                  style: theme.textTheme.titleSmall,
                ),
                const SizedBox(height: 10),
                SegmentedButton<String>(
                  segments: [
                    ButtonSegment(
                      value: 'vi',
                      label: Text(l10n.languageVietnamese),
                    ),
                    ButtonSegment(
                      value: 'en',
                      label: Text(l10n.languageEnglish),
                    ),
                  ],
                  selected: {locale.languageCode},
                  onSelectionChanged: (selection) => ref
                      .read(localeProvider.notifier)
                      .setLocale(Locale(selection.first)),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
        SectionHeader(
          title: l10n.settingsCycleSectionTitle,
          subtitle: l10n.settingsCycleSectionSubtitle,
        ),
        const SizedBox(height: 8),
        Card(
          child: Column(
            children: [
              ListTile(
                leading: Icon(
                  Icons.calendar_month_outlined,
                  color: theme.colorScheme.primary,
                ),
                title: Text(l10n.settingsEditCycleTitle),
                subtitle: Text(l10n.settingsEditCycleSubtitle(cycleDay)),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => _openEditCycleSheet(l10n),
              ),
              const Divider(),
              ListTile(
                leading: Icon(
                  Icons.refresh_rounded,
                  color: theme.colorScheme.primary,
                ),
                title: Text(l10n.settingsRerunOnboardingTitle),
                subtitle: Text(l10n.settingsRerunOnboardingSubtitle),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.push('/onboarding'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        SectionHeader(
          title: l10n.settingsBackupSectionTitle,
          subtitle: l10n.settingsBackupSectionSubtitle,
        ),
        const SizedBox(height: 8),
        Card(
          child: Column(
            children: [
              ListTile(
                leading: Icon(
                  Icons.upload_file_outlined,
                  color: theme.colorScheme.primary,
                ),
                title: Text(l10n.settingsExportTitle),
                subtitle: Text(l10n.settingsExportSubtitle),
                trailing: _exporting
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.chevron_right),
                onTap: _exporting ? null : () => _exportBackup(l10n),
              ),
              const Divider(),
              ListTile(
                leading: Icon(
                  Icons.download_for_offline_outlined,
                  color: theme.colorScheme.primary,
                ),
                title: Text(l10n.settingsImportTitle),
                subtitle: Text(l10n.settingsImportSubtitle),
                trailing: _importing
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.chevron_right),
                onTap: _importing ? null : () => _importBackup(l10n),
              ),
            ],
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
