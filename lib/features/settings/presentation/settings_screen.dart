import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/database/database.dart';
import '../../../core/database/database_provider.dart';
import '../../../core/l10n/dusk_strings.dart';
import '../../../core/notifications/notification_providers.dart';
import '../../../core/settings/app_settings_service.dart';
import '../../../core/theme/dusk_theme.dart';
import '../../../core/utils/dusk_feedback.dart';
import '../../../core/utils/external_link_service.dart';
import '../../../core/utils/french_date_format.dart';
import '../../crises/application/crises_providers.dart';
import '../../medications/application/medications_providers.dart';
import '../../reports/application/backup_file_service.dart';
import '../../reports/application/local_backup_service.dart';
import '../../reports/application/reports_providers.dart';

/// Écran des paramètres généraux : langue, notification 1-Tap, export/import
/// JSON, suppression complète des données et lien GitHub pour donner un avis.
class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  static const String githubRepoUrl = 'https://github.com/Tacosknight/Dusk';

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  final ExternalLinkService _externalLinks = const ExternalLinkService();
  String? _statusMessage;

  Future<void> _exportBackupJson() async {
    final DuskStrings s = DuskStrings.of(context);
    DuskFeedback.medium();
    final String json =
        await ref.read(localBackupServiceProvider).exportToJsonString();

    final DateTime now = DateTime.now();
    final String dateTag =
        '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
    final String filename = 'dusk_backup_$dateTag.json';

    final BackupFileService fileService = ref.read(backupFileServiceProvider);
    if (fileService.isSupported) {
      final bool saved = await fileService.saveJsonFile(
        filename: filename,
        content: json,
      );
      if (!mounted) {
        return;
      }
      if (saved) {
        setState(() => _statusMessage = s.backupSaved);
        DuskFeedback.showSnackBar(context, s.backupSaved);
      } else {
        setState(() => _statusMessage = s.backupCancelled);
      }
      return;
    }

    await Clipboard.setData(ClipboardData(text: json));
    if (!mounted) {
      return;
    }
    setState(() => _statusMessage = s.backupCopied);
    DuskFeedback.showSnackBar(context, s.backupCopied);
  }

  Future<void> _applyRestore(String rawJson) async {
    final DuskStrings s = DuskStrings.of(context);
    final BackupRestoreSummary summary = await ref
        .read(localBackupServiceProvider)
        .restoreFromJsonString(rawJson);

    ref.invalidate(monthlyCalendarSummaryProvider);
    ref.invalidate(medicalReportDataProvider);
    ref.invalidate(dailyPreventiveChecklistProvider);
    try {
      final List<Medication> restoredMeds =
          await ref.read(medicationsDaoProvider).getActiveMedications();
      await ref
          .read(notificationServiceProvider)
          .rescheduleAllPreventiveReminders(restoredMeds);
    } catch (_) {
      // Ne bloque pas la restauration hors Android.
    }

    DuskFeedback.medium();
    if (!mounted) {
      return;
    }
    final String msg = s.restoreSuccess(
      summary.medicationsCount,
      summary.crisisEventsCount,
    );
    setState(() => _statusMessage = msg);
    DuskFeedback.showSnackBar(context, msg);
  }

  Future<bool> _confirmRestoreDialog(ValidatedBackupPayload payload) async {
    final DuskStrings s = DuskStrings.of(context);
    final String exportDate = FrenchDateFormat.dayMonth(
      payload.exportedAt,
      isEnglish: s.isEn,
    );
    final String exportTime = FrenchDateFormat.timeHm(payload.exportedAt);

    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext ctx) {
        return AlertDialog(
          backgroundColor: DuskColors.surfaceContainer,
          title: Text(
            s.confirmRestoreTitle,
            style: const TextStyle(color: DuskColors.onSurface),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Text(
                s.confirmRestoreBody,
                style: const TextStyle(
                  fontSize: 13,
                  color: DuskColors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: DuskColors.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: DuskColors.outlineVariant),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      s.exportedOn(exportDate, exportTime),
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: DuskColors.onSurface,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      s.backupPreviewCounts(
                        payload.medications.length,
                        payload.medicationLogs.length,
                        payload.crisisEvents.length,
                      ),
                      style: const TextStyle(
                        fontSize: 13,
                        color: DuskColors.onSurfaceVariant,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: Text(
                s.cancel,
                style: const TextStyle(color: DuskColors.onSurfaceVariant),
              ),
            ),
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(true),
              child: Text(
                s.replaceAndRestore,
                style: const TextStyle(
                  color: DuskColors.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        );
      },
    );
    return confirmed ?? false;
  }

  Future<void> _restoreFromFileOrDialog() async {
    final DuskStrings s = DuskStrings.of(context);
    final BackupFileService fileService = ref.read(backupFileServiceProvider);
    if (fileService.isSupported) {
      final String? pickedJson = await fileService.pickJsonFile();
      if (!mounted || pickedJson == null) {
        return;
      }
      try {
        final ValidatedBackupPayload payload = ref
            .read(localBackupServiceProvider)
            .validateBackupJson(pickedJson);
        final bool confirmed = await _confirmRestoreDialog(payload);
        if (!mounted || !confirmed) {
          if (mounted) {
            setState(() => _statusMessage = s.restoreCancelled);
          }
          return;
        }
        await _applyRestore(pickedJson);
      } on BackupValidationException catch (e) {
        DuskFeedback.light();
        if (!mounted) {
          return;
        }
        setState(() => _statusMessage = e.message);
        DuskFeedback.showSnackBar(context, e.message, isWarmAccent: true);
      }
      return;
    }

    await _openManualRestoreDialog();
  }

  Future<void> _openManualRestoreDialog() async {
    final DuskStrings s = DuskStrings.of(context);
    final TextEditingController ctrl = TextEditingController();
    String? errorText;

    await showDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) {
        return StatefulBuilder(
          builder: (BuildContext ctx, StateSetter setDialogState) {
            return AlertDialog(
              backgroundColor: DuskColors.surfaceContainer,
              title: Text(
                s.manualRestoreTitle,
                style: const TextStyle(color: DuskColors.onSurface),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Text(
                    s.manualRestoreHint,
                    style: const TextStyle(
                      fontSize: 13,
                      color: DuskColors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: ctrl,
                    maxLines: 5,
                    style: const TextStyle(
                      fontSize: 12,
                      color: DuskColors.onSurface,
                    ),
                    decoration: InputDecoration(
                      hintText: '{"app": "dusk", "schemaVersion": 1, ...}',
                      hintStyle:
                          const TextStyle(color: DuskColors.onSurfaceVariant),
                      filled: true,
                      fillColor: DuskColors.surfaceContainerLow,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                  if (errorText != null) ...<Widget>[
                    const SizedBox(height: 8),
                    Text(
                      errorText!,
                      style: const TextStyle(
                        fontSize: 12,
                        color: DuskColors.primary,
                      ),
                    ),
                  ],
                ],
              ),
              actions: <Widget>[
                TextButton(
                  onPressed: () => Navigator.of(ctx).pop(),
                  child: Text(
                    s.cancel,
                    style: const TextStyle(color: DuskColors.onSurfaceVariant),
                  ),
                ),
                TextButton(
                  onPressed: () async {
                    try {
                      await _applyRestore(ctrl.text);
                      if (ctx.mounted) {
                        Navigator.of(ctx).pop();
                      }
                    } on BackupValidationException catch (e) {
                      setDialogState(() => errorText = e.message);
                    }
                  },
                  child: Text(
                    s.restore,
                    style: const TextStyle(
                      color: DuskColors.secondary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            );
          },
        );
      },
    );

    ctrl.dispose();
  }

  Future<void> _confirmDeleteAllData() async {
    final DuskStrings s = DuskStrings.of(context);
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext ctx) {
        return AlertDialog(
          backgroundColor: DuskColors.surfaceContainer,
          title: Text(
            s.deleteAllDialogTitle,
            style: const TextStyle(color: DuskColors.onSurface),
          ),
          content: Text(
            s.deleteAllDialogBody,
            style: const TextStyle(
              fontSize: 13,
              color: DuskColors.onSurfaceVariant,
            ),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: Text(
                s.cancel,
                style: const TextStyle(color: DuskColors.onSurfaceVariant),
              ),
            ),
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(true),
              child: Text(
                s.deleteAllConfirmAction,
                style: const TextStyle(
                  color: DuskColors.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) {
      return;
    }

    try {
      final List<Medication> activeMeds =
          await ref.read(medicationsDaoProvider).getActiveMedications();
      final notifService = ref.read(notificationServiceProvider);
      for (final Medication med in activeMeds) {
        await notifService.cancelMedicationReminders(med.id);
      }
    } catch (_) {
      // Ne bloque pas la suppression hors Android.
    }

    await ref.read(localBackupServiceProvider).clearAllData();
    ref.invalidate(monthlyCalendarSummaryProvider);
    ref.invalidate(medicalReportDataProvider);
    ref.invalidate(dailyPreventiveChecklistProvider);

    DuskFeedback.medium();
    if (!mounted) {
      return;
    }
    setState(() => _statusMessage = s.allDataDeleted);
    DuskFeedback.showSnackBar(context, s.allDataDeleted, isWarmAccent: true);
  }

  Future<void> _openGithubFeedback() async {
    final DuskStrings s = DuskStrings.of(context);
    DuskFeedback.selection();
    final bool opened =
        await _externalLinks.openUrl(SettingsScreen.githubRepoUrl);
    if (!mounted || opened) {
      return;
    }
    DuskFeedback.showSnackBar(context, s.linkCopiedFallback);
  }

  @override
  Widget build(BuildContext context) {
    final DuskStrings s = DuskStrings.of(context);
    final AsyncValue<bool> quickNotifAsync =
        ref.watch(quickCrisisNotificationSettingProvider);
    final AppLanguage currentLang =
        ref.watch(appLanguageSettingProvider).value ?? AppLanguage.system;

    return Scaffold(
      backgroundColor: DuskColors.background,
      appBar: AppBar(
        backgroundColor: DuskColors.background,
        foregroundColor: DuskColors.onSurface,
        title: Text(
          s.settingsTitle,
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w700,
            color: DuskColors.onSurface,
          ),
        ),
      ),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
          children: <Widget>[
            // 1. Préférences : Langue & Notification permanente 1-Tap
            Material(
              color: DuskColors.surfaceContainer,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                side: const BorderSide(color: DuskColors.outlineVariant),
              ),
              clipBehavior: Clip.antiAlias,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Text(
                      s.preferencesSection,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: DuskColors.onSurface,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      s.languageTitle,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: DuskColors.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: AppLanguage.values.map((AppLanguage lang) {
                        final bool selected = lang == currentLang;
                        final String label = switch (lang) {
                          AppLanguage.system => s.languageSystem,
                          AppLanguage.fr => s.languageFrench,
                          AppLanguage.en => s.languageEnglish,
                        };
                        return Expanded(
                          child: Padding(
                            padding: EdgeInsets.only(
                              right: lang == AppLanguage.en ? 0 : 8,
                            ),
                            child: InkWell(
                              onTap: () {
                                DuskFeedback.selection();
                                ref
                                    .read(appLanguageSettingProvider.notifier)
                                    .setLanguage(lang);
                              },
                              borderRadius: BorderRadius.circular(9999),
                              child: Container(
                                constraints:
                                    const BoxConstraints(minHeight: 44),
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: selected
                                      ? DuskColors.surfaceContainerHigh
                                      : DuskColors.surfaceContainerLow,
                                  borderRadius: BorderRadius.circular(9999),
                                  border: Border.all(
                                    color: selected
                                        ? DuskColors.outline
                                        : DuskColors.outlineVariant,
                                  ),
                                ),
                                child: Text(
                                  label,
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: selected
                                        ? DuskColors.onSurface
                                        : DuskColors.onSurfaceVariant,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        );
                      }).toList(growable: false),
                    ),
                    const Divider(color: DuskColors.outlineVariant, height: 24),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        s.persistentNotifTitle,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: DuskColors.onSurface,
                        ),
                      ),
                      subtitle: Text(
                        s.persistentNotifSubtitle,
                        style: const TextStyle(
                          fontSize: 13,
                          color: DuskColors.onSurfaceVariant,
                        ),
                      ),
                      activeThumbColor: DuskColors.secondary,
                      value: quickNotifAsync.value ?? true,
                      onChanged: (bool enabled) async {
                        DuskFeedback.selection();
                        await ref
                            .read(
                              quickCrisisNotificationSettingProvider.notifier,
                            )
                            .setEnabled(enabled);
                        if (context.mounted) {
                          DuskFeedback.showSnackBar(
                            context,
                            enabled ? s.shortcutEnabled : s.shortcutHidden,
                            isWarmAccent: !enabled,
                          );
                        }
                      },
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            // 2. Données locales : Export, Import et Suppression complète
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: DuskColors.surfaceContainer,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: DuskColors.outlineVariant),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Text(
                    s.localDataSection,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: DuskColors.onSurface,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: DuskColors.surfaceContainerHigh,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: DuskColors.outlineVariant),
                    ),
                    child: Row(
                      children: <Widget>[
                        const Icon(
                          Icons.lock_outline,
                          size: 20,
                          color: DuskColors.secondary,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            s.localPrivacyBadge,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: DuskColors.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size.fromHeight(48),
                            foregroundColor: DuskColors.onSurface,
                            side: const BorderSide(
                              color: DuskColors.outlineVariant,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          onPressed: _exportBackupJson,
                          icon: const Icon(Icons.upload_file_outlined, size: 18),
                          label: Text(
                            s.exportDataButton,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size.fromHeight(48),
                            foregroundColor: DuskColors.onSurface,
                            side: const BorderSide(
                              color: DuskColors.outlineVariant,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          onPressed: _restoreFromFileOrDialog,
                          icon: const Icon(Icons.download_outlined, size: 18),
                          label: Text(
                            s.importDataButton,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(48),
                      foregroundColor: DuskColors.primary,
                      side: BorderSide(
                        color: DuskColors.primary.withAlpha(140),
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    onPressed: _confirmDeleteAllData,
                    icon: const Icon(Icons.delete_forever_outlined, size: 18),
                    label: Text(
                      s.deleteAllDataButton,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  if (_statusMessage != null) ...<Widget>[
                    const SizedBox(height: 10),
                    Text(
                      _statusMessage!,
                      style: const TextStyle(
                        fontSize: 13,
                        color: DuskColors.secondary,
                      ),
                    ),
                  ],
                ],
              ),
            ),

            const SizedBox(height: 20),

            // 3. Avis & GitHub
            Material(
              color: DuskColors.surfaceContainer,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                side: const BorderSide(color: DuskColors.outlineVariant),
              ),
              clipBehavior: Clip.antiAlias,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Text(
                      s.feedbackSection,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: DuskColors.onSurface,
                      ),
                    ),
                    const SizedBox(height: 12),
                    InkWell(
                      onTap: _openGithubFeedback,
                      borderRadius: BorderRadius.circular(14),
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: DuskColors.surfaceContainerLow,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: DuskColors.outlineVariant),
                        ),
                        child: Row(
                          children: <Widget>[
                            const Icon(
                              Icons.feedback_outlined,
                              size: 22,
                              color: DuskColors.secondary,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Text(
                                    s.giveFeedbackTitle,
                                    style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                      color: DuskColors.onSurface,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    s.giveFeedbackSubtitle,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: DuskColors.onSurfaceVariant,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  const Text(
                                    'github.com/Tacosknight/Dusk',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: DuskColors.secondary,
                                      decoration: TextDecoration.underline,
                                      decorationColor: DuskColors.secondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            const Icon(
                              Icons.open_in_new,
                              size: 18,
                              color: DuskColors.onSurfaceVariant,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),
            Text(
              '${s.footerTagline} · v1.2.0',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 12,
                color: DuskColors.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
