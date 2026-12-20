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
import '../../../core/utils/french_date_format.dart';
import '../../crises/application/crises_providers.dart';
import '../../medications/application/medications_providers.dart';
import '../../settings/presentation/settings_screen.dart';
import '../application/backup_file_service.dart';
import '../application/local_backup_service.dart';
import '../application/reports_providers.dart';
import '../domain/medical_report_models.dart';

class ReportsScreen extends ConsumerStatefulWidget {
  const ReportsScreen({super.key});

  @override
  ConsumerState<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends ConsumerState<ReportsScreen> {
  ReportPeriod _selectedPeriod = ReportPeriod.days30;
  String? _statusMessage;
  bool _generatingPdf = false;

  Future<void> _generateAndSharePdf(MedicalReportData data) async {
    if (_generatingPdf) {
      return;
    }
    final DuskStrings s = DuskStrings.of(context);
    DuskFeedback.medium();
    setState(() {
      _generatingPdf = true;
      _statusMessage = null;
    });
    try {
      await ref.read(medicalPdfGeneratorProvider).sharePdf(
            data,
            filename: s.isEn
                ? 'dusk_report_${_selectedPeriod.days}d.pdf'
                : 'dusk_rapport_${_selectedPeriod.days}j.pdf',
            isEnglish: s.isEn,
          );
      if (mounted) {
        setState(() => _statusMessage = s.pdfReadyMessage);
      }
    } catch (e) {
      if (mounted) {
        setState(() => _statusMessage = s.pdfExportError(e));
      }
    } finally {
      if (mounted) {
        setState(() => _generatingPdf = false);
      }
    }
  }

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

    // Fallback hors Android (ex: desktop/test) : copie dans le presse-papiers.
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
      // Ne bloque pas la restauration si le service natif est indisponible.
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
      if (!mounted) {
        return;
      }
      if (pickedJson == null) {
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

  @override
  Widget build(BuildContext context) {
    final DuskStrings s = DuskStrings.of(context);
    final AsyncValue<MedicalReportData> reportAsync =
        ref.watch(medicalReportDataProvider(period: _selectedPeriod));
    final AsyncValue<bool> quickNotifAsync =
        ref.watch(quickCrisisNotificationSettingProvider);
    final AppLanguage currentLang =
        ref.watch(appLanguageSettingProvider).value ?? AppLanguage.system;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 28),
      children: <Widget>[
        // 1. En-tête
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[
            Expanded(
              child: Text(
                s.reportScreenTitle,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w700,
                  color: DuskColors.onSurface,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Tooltip(
              message: s.settingsTooltip,
              child: InkWell(
                onTap: () {
                  DuskFeedback.selection();
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const SettingsScreen(),
                    ),
                  );
                },
                borderRadius: BorderRadius.circular(9999),
                child: Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: DuskColors.surfaceContainer,
                    shape: BoxShape.circle,
                    border: Border.all(color: DuskColors.outlineVariant),
                  ),
                  child: const Icon(
                    Icons.settings_outlined,
                    size: 22,
                    color: DuskColors.onSurfaceVariant,
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        // 2. Carte principale : Synthèse de consultation (PDF 1 page)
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
                s.pdfCardTitle,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: DuskColors.onSurface,
                ),
              ),
              const SizedBox(height: 16),

              // Sélecteur de période (30j / 90j — 100 % gratuit)
              Row(
                children: ReportPeriod.values.map((ReportPeriod period) {
                  final bool selected = period == _selectedPeriod;
                  return Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(
                        right: period == ReportPeriod.days30 ? 8 : 0,
                      ),
                      child: InkWell(
                        onTap: () {
                          DuskFeedback.selection();
                          setState(() => _selectedPeriod = period);
                        },
                        borderRadius: BorderRadius.circular(9999),
                        child: Container(
                          constraints: const BoxConstraints(minHeight: 48),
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
                            s.reportPeriodLabel(period),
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
              const SizedBox(height: 16),

              // Mini-aperçu fiche médicale
              reportAsync.when(
                loading: () => const Padding(
                  padding: EdgeInsets.symmetric(vertical: 20),
                  child: Center(
                    child: CircularProgressIndicator(
                      color: DuskColors.secondary,
                      strokeWidth: 2,
                    ),
                  ),
                ),
                error: (Object err, StackTrace _) => Text(
                  s.reportCalcError(err),
                  style: const TextStyle(color: DuskColors.onSurfaceVariant),
                ),
                data: (MedicalReportData data) {
                  final int totalPrnIntakes = data.acuteUsageSummaries.fold<int>(
                    0,
                    (int sum, AcuteMedicationUsageSummary item) =>
                        sum + item.totalIntakes,
                  );

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: DuskColors.surfaceContainerLow,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: DuskColors.outlineVariant),
                        ),
                        child: Column(
                          children: <Widget>[
                            Wrap(
                              alignment: WrapAlignment.spaceBetween,
                              runSpacing: 4,
                              spacing: 8,
                              children: <Widget>[
                                Text(
                                  s.previewCardTitle,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: DuskColors.onSurface,
                                  ),
                                ),
                                Text(
                                  FrenchDateFormat.periodRange(
                                    data.periodStart,
                                    data.periodEnd,
                                    isEnglish: s.isEn,
                                  ),
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: DuskColors.onSurfaceVariant,
                                    fontFeatures: <FontFeature>[
                                      FontFeature.tabularFigures(),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const Divider(
                              color: DuskColors.outlineVariant,
                              height: 20,
                            ),
                            Row(
                              children: <Widget>[
                                _PreviewMetric(
                                  value: s.daysShort(data.totalCrisisDays),
                                  label: s.metricCrisisDays,
                                  color: DuskColors.primary,
                                ),
                                _PreviewMetric(
                                  value: data.averageSeverity == null
                                      ? '—'
                                      : '${s.isEn ? data.averageSeverity!.toStringAsFixed(1) : data.averageSeverity!.toStringAsFixed(1).replaceAll('.', ',')} / 10',
                                  label: s.metricAvgSeverity,
                                  color: DuskColors.primary,
                                ),
                                _PreviewMetric(
                                  value: s.intakesCount(totalPrnIntakes),
                                  label: s.metricAcuteIntakes,
                                  color: DuskColors.secondary,
                                ),
                              ],
                            ),
                            if (data.hasOveruseAlert) ...<Widget>[
                              const SizedBox(height: 12),
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: DuskColors.surfaceContainer,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: DuskColors.primary.withAlpha(120),
                                  ),
                                ),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    const Icon(
                                      Icons.info_outline,
                                      size: 16,
                                      color: DuskColors.primary,
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        s.overuseBannerText(
                                          data.overuseAlerts
                                              .map(
                                                (AcuteMedicationUsageSummary
                                                        item) =>
                                                    s.overuseItemSummary(
                                                  item.displayName,
                                                  item.distinctTreatmentDays,
                                                  item.periodOveruseThreshold,
                                                ),
                                              )
                                              .join(', '),
                                        ),
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: DuskColors.onSurface,
                                          height: 1.35,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                            if (data.topTags.isNotEmpty) ...<Widget>[
                              const SizedBox(height: 10),
                              Align(
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  s.frequentTagsLine(
                                    data.topTags
                                        .map(
                                          (({String tag, int count}) t) =>
                                              '${s.displayTag(t.tag)} (${t.count})',
                                        )
                                        .join(', '),
                                  ),
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: DuskColors.onSurfaceVariant,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Gros bouton vert sauge
                      SizedBox(
                        height: 56,
                        child: FilledButton.icon(
                          style: FilledButton.styleFrom(
                            backgroundColor: DuskColors.secondary,
                            foregroundColor: DuskColors.onSecondary,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                          ),
                          onPressed: _generatingPdf
                              ? null
                              : () => _generateAndSharePdf(data),
                          icon: const Icon(Icons.picture_as_pdf_outlined),
                          label: Text(
                            s.generateSharePdf,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),

        const SizedBox(height: 20),

        // 3. Carte Préférences : Notification permanente 1-Tap & Langue
        Material(
          color: DuskColors.surfaceContainer,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: const BorderSide(color: DuskColors.outlineVariant),
          ),
          clipBehavior: Clip.antiAlias,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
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
                        .read(quickCrisisNotificationSettingProvider.notifier)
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
                const Divider(color: DuskColors.outlineVariant, height: 16),
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        s.languageTitle,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: DuskColors.onSurface,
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
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 20),

        // 4. Carte Confidentialité 100 % locale + Backup/Restore fichier JSON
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
                s.localPrivacyTitle,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: DuskColors.onSurface,
                ),
              ),
              const SizedBox(height: 12),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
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
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(48),
                        foregroundColor: DuskColors.onSurface,
                        side:
                            const BorderSide(color: DuskColors.outlineVariant),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      onPressed: _exportBackupJson,
                      child: Text(
                        s.backupButton,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(0, 48),
                      foregroundColor: DuskColors.onSurface,
                      side: const BorderSide(color: DuskColors.outlineVariant),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    onPressed: _restoreFromFileOrDialog,
                    child: Text(
                      s.restore,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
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
        Text(
          s.footerTagline,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 14,
            color: DuskColors.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _PreviewMetric extends StatelessWidget {
  const _PreviewMetric({
    required this.value,
    required this.label,
    required this.color,
  });

  final String value;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: <Widget>[
          Text(
            value,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: color,
              fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              color: DuskColors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
