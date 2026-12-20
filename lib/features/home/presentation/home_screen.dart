import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/database/database.dart';
import '../../../core/l10n/dusk_strings.dart';
import '../../../core/notifications/notification_diagnostic_state.dart';
import '../../../core/notifications/notification_providers.dart';
import '../../../core/theme/dusk_theme.dart';
import '../../../core/theme/ultra_dark_mode_provider.dart';
import '../../../core/utils/dusk_feedback.dart';
import '../../../core/utils/french_date_format.dart';
import '../../crises/application/crises_providers.dart';
import '../../crises/presentation/crisis_detail_screen.dart';
import '../../medications/application/medications_providers.dart';
import '../../medications/domain/medication_models.dart';
import '../../settings/presentation/settings_screen.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({
    super.key,
    required this.onOpenMedicationsTab,
  });

  final VoidCallback onOpenMedicationsTab;

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  bool _batteryBannerDismissed = false;

  Future<void> _declareCrisisOneTap() async {
    DuskFeedback.medium();
    final CrisisEvent draft =
        await ref.read(crisesControllerProvider.notifier).declareOneTap();
    if (!mounted) {
      return;
    }
    final DuskStrings s = DuskStrings.of(context);
    DuskFeedback.showSnackBar(
      context,
      s.crisisTimestamped(FrenchDateFormat.timeHm(draft.startedAt)),
      isWarmAccent: true,
    );
  }

  Future<void> _endOpenCrisis(CrisisEvent crisis) async {
    final DateTime now = DateTime.now();
    final DateTime endedAt =
        now.isBefore(crisis.startedAt) ? crisis.startedAt : now;
    final Duration duration = endedAt.difference(crisis.startedAt);
    final CrisesController controller =
        ref.read(crisesControllerProvider.notifier);

    DuskFeedback.medium();
    await controller.completeDraftOrUpdate(
      crisisId: crisis.id,
      endedAt: endedAt,
      isDraft: crisis.isDraft,
    );
    if (!mounted) {
      return;
    }
    final DuskStrings s = DuskStrings.of(context);
    _showCalmSnackBar(
      s.crisisClosed(
        FrenchDateFormat.durationLabel(duration, isEnglish: s.isEn),
      ),
      actionLabel: s.undo,
      onAction: () {
        DuskFeedback.light();
        controller.completeDraftOrUpdate(
          crisisId: crisis.id,
          clearEndedAt: true,
          isDraft: crisis.isDraft,
        );
      },
    );
  }

  Future<void> _togglePreventiveItem(DailyPreventiveItem item) async {
    final MedicationsController controller =
        ref.read(medicationsControllerProvider.notifier);

    if (item.isTaken && item.log != null) {
      DuskFeedback.light();
      await controller.undoLastIntake(item.log!.id);
      if (!mounted) {
        return;
      }
      final DuskStrings s = DuskStrings.of(context);
      _showCalmSnackBar(
        s.intakeCancelled(item.medication.name),
        isWarmAccent: true,
      );
      return;
    }

    DuskFeedback.medium();
    final LogMedicationResult result = await controller.logIntake(
      medicationId: item.medication.id,
      scheduledSlot: item.scheduledSlot,
    );
    if (!mounted) {
      return;
    }
    final DuskStrings s = DuskStrings.of(context);
    _showCalmSnackBar(
      s.intakeValidated(
        item.medication.name,
        FrenchDateFormat.stockNumber(result.newStock, isEnglish: s.isEn),
      ),
      actionLabel: s.undo,
      onAction: () {
        DuskFeedback.light();
        controller.undoLastIntake(result.log.id);
      },
    );
  }

  Future<void> _openStandalonePrnSheet() async {
    final List<Medication> acuteMeds =
        await ref.read(acuteMedicationsProvider.future);
    if (!mounted) {
      return;
    }

    if (acuteMeds.isEmpty) {
      final DuskStrings s = DuskStrings.of(context);
      _showCalmSnackBar(s.addAcuteFirst);
      return;
    }

    Medication selected = acuteMeds.first;
    double dose = selected.defaultDose;
    final DuskStrings s = DuskStrings.of(context);

    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: DuskColors.surfaceContainer,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        side: BorderSide(color: DuskColors.outlineVariant),
      ),
      builder: (BuildContext sheetContext) {
        return StatefulBuilder(
          builder: (BuildContext ctx, StateSetter setSheetState) {
            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Text(
                      s.prnSheetTitle,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: DuskColors.onSurface,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: acuteMeds.map((Medication med) {
                        final bool isSelected = med.id == selected.id;
                        final String label = med.dosageLabel.isEmpty
                            ? med.name
                            : '${med.name} ${med.dosageLabel}';
                        return _DuskPill(
                          label: label,
                          selected: isSelected,
                          activeColor: DuskColors.secondary,
                          activeTextColor: DuskColors.onSecondary,
                          onTap: () {
                            setSheetState(() {
                              selected = med;
                              dose = med.defaultDose;
                            });
                          },
                        );
                      }).toList(growable: false),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      s.doseTakenLabel,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: DuskColors.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: const <double>[0.5, 1.0, 1.5, 2.0].map((double v) {
                        return _DuskPill(
                          label: FrenchDateFormat.stockNumber(
                            v,
                            isEnglish: s.isEn,
                          ),
                          selected: dose == v,
                          activeColor: DuskColors.surfaceContainerHigh,
                          activeTextColor: DuskColors.onSurface,
                          onTap: () => setSheetState(() => dose = v),
                        );
                      }).toList(growable: false),
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      height: 56,
                      child: FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: DuskColors.secondary,
                          foregroundColor: DuskColors.onSecondary,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        onPressed: () async {
                          final MedicationsController controller =
                              ref.read(medicationsControllerProvider.notifier);
                          DuskFeedback.medium();
                          final LogMedicationResult result =
                              await controller.logIntake(
                            medicationId: selected.id,
                            dosageTaken: dose,
                          );
                          if (ctx.mounted) {
                            Navigator.of(ctx).pop();
                          }
                          if (!mounted) {
                            return;
                          }
                          _showCalmSnackBar(
                            s.prnRecorded(
                              selected.name,
                              FrenchDateFormat.stockNumber(
                                result.newStock,
                                isEnglish: s.isEn,
                              ),
                            ),
                            actionLabel: s.undo,
                            onAction: () =>
                                controller.undoLastIntake(result.log.id),
                          );
                        },
                        child: Text(
                          s.validateIntake,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _showCalmSnackBar(
    String message, {
    bool isWarmAccent = false,
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    DuskFeedback.showSnackBar(
      context,
      message,
      isWarmAccent: isWarmAccent,
      actionLabel: actionLabel,
      onAction: onAction,
    );
  }

  String _formatOpenCrisisLabel(
    CrisisEvent crisis,
    DateTime today,
    DuskStrings s,
  ) {
    final DateTime startDay = DateTime(
      crisis.startedAt.year,
      crisis.startedAt.month,
      crisis.startedAt.day,
    );
    final String time = FrenchDateFormat.timeHm(crisis.startedAt);
    if (startDay == today) {
      return s.openCrisisSince(time);
    }
    return s.openCrisisOn(
      FrenchDateFormat.dayMonth(crisis.startedAt, isEnglish: s.isEn),
      time,
    );
  }

  @override
  Widget build(BuildContext context) {
    final DuskStrings s = DuskStrings.of(context);
    final DateTime now = DateTime.now();
    final DateTime today = DateTime(now.year, now.month, now.day);
    final bool ultraDark = ref.watch(ultraDarkModeProvider);
    final AsyncValue<List<DailyPreventiveItem>> checklistAsync =
        ref.watch(dailyPreventiveChecklistProvider(today));
    final AsyncValue<NotificationDiagnosticState> diagnosticAsync =
        ref.watch(notificationDiagnosticProvider);
    final CrisisEvent? openCrisis = ref.watch(latestOpenCrisisProvider).maybeWhen(
          data: (CrisisEvent? c) => c,
          orElse: () => null,
        );

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 28),
      children: <Widget>[
        // 1. En-tête minimaliste
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[
            Expanded(
              child: Text(
                FrenchDateFormat.headerDate(now, isEnglish: s.isEn),
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w700,
                  color: DuskColors.onSurface,
                  fontFeatures: <FontFeature>[FontFeature.tabularFigures()],
                ),
              ),
            ),
            const SizedBox(width: 8),
            Tooltip(
              message: s.ultraDarkTooltip,
              child: InkWell(
                onTap: () => ref.read(ultraDarkModeProvider.notifier).toggle(),
                borderRadius: BorderRadius.circular(9999),
                child: Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: DuskColors.surfaceContainer,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: ultraDark
                          ? DuskColors.outline
                          : DuskColors.outlineVariant,
                    ),
                  ),
                  child: Icon(
                    ultraDark
                        ? Icons.visibility_off_outlined
                        : Icons.bedtime_outlined,
                    size: 22,
                    color: ultraDark
                        ? DuskColors.onSurface
                        : DuskColors.onSurfaceVariant,
                  ),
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

        // Bannière discrète anti-Doze / optimisation batterie si nécessaire
        if (!_batteryBannerDismissed)
          diagnosticAsync.maybeWhen(
            data: (NotificationDiagnosticState diag) {
              if (!diag.needsAttention) {
                return const SizedBox.shrink();
              }
              return Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: DuskColors.surfaceContainer,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: DuskColors.outlineVariant),
                  ),
                  child: Row(
                    children: <Widget>[
                      const Icon(
                        Icons.notifications_active_outlined,
                        size: 20,
                        color: DuskColors.primary,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          diag.needsBatteryBanner
                              ? s.batteryBannerText
                              : s.exactAlarmBannerText,
                          style: const TextStyle(
                            fontSize: 13,
                            color: DuskColors.onSurfaceVariant,
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: () {
                          final NotificationDiagnostic ctrl = ref
                              .read(notificationDiagnosticProvider.notifier);
                          if (diag.needsBatteryBanner) {
                            ctrl.openBatteryOptimizationSettings();
                          } else {
                            ctrl.requestPermissions();
                          }
                        },
                        child: Text(
                          s.configure,
                          style: const TextStyle(
                            color: DuskColors.primary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(
                          Icons.close,
                          size: 18,
                          color: DuskColors.onSurfaceVariant,
                        ),
                        onPressed: () =>
                            setState(() => _batteryBannerDismissed = true),
                      ),
                    ],
                  ),
                ),
              );
            },
            orElse: () => const SizedBox.shrink(),
          ),

        // 2. Zone héroïque centrale : Déclarer une crise (1-Tap, 88dp)
        SizedBox(
          width: double.infinity,
          child: Material(
            color: DuskColors.primary,
            borderRadius: BorderRadius.circular(24),
            child: InkWell(
              onTap: _declareCrisisOneTap,
              borderRadius: BorderRadius.circular(24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 88),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      Text(
                        s.declareCrisisTitle,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: DuskColors.onPrimary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        s.declareCrisisSubtitle,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 14,
                          color: Color(0xCC000000),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),

        if (openCrisis != null) ...<Widget>[
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: DuskColors.surfaceContainer,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: DuskColors.outlineVariant),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    const Icon(
                      Icons.timelapse_outlined,
                      size: 16,
                      color: DuskColors.primary,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _formatOpenCrisisLabel(openCrisis, today, s),
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: DuskColors.onSurface,
                          fontFeatures: <FontFeature>[
                            FontFeature.tabularFigures(),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: <Widget>[
                    TextButton(
                      onPressed: () => _endOpenCrisis(openCrisis),
                      child: Text(
                        s.finishCrisis,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          color: DuskColors.secondary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 4),
                    TextButton(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) =>
                                CrisisDetailScreen(crisisId: openCrisis.id),
                          ),
                        );
                      },
                      child: Text(
                        s.completeCrisis,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          color: DuskColors.primary,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],

        const SizedBox(height: 28),

        // 3. Section Traitement de fond — Aujourd'hui
        AnimatedOpacity(
          duration: const Duration(milliseconds: 120),
          opacity: ultraDark ? 0.65 : 1.0,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Text(
                s.preventiveTodayTitle,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: DuskColors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 12),
              checklistAsync.when(
                loading: () => const Padding(
                  padding: EdgeInsets.symmetric(vertical: 24),
                  child: Center(
                    child: CircularProgressIndicator(
                      color: DuskColors.secondary,
                      strokeWidth: 2,
                    ),
                  ),
                ),
                error: (Object err, StackTrace _) => Text(
                  s.loadMedsError(err),
                  style: const TextStyle(color: DuskColors.onSurfaceVariant),
                ),
                data: (List<DailyPreventiveItem> items) {
                  if (items.isEmpty) {
                    return Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: DuskColors.surfaceContainer,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: DuskColors.outlineVariant),
                      ),
                      child: Row(
                        children: <Widget>[
                          Expanded(
                            child: Text(
                              s.noPreventivePlanned,
                              style: const TextStyle(
                                color: DuskColors.onSurfaceVariant,
                                fontSize: 14,
                              ),
                            ),
                          ),
                          TextButton(
                            onPressed: widget.onOpenMedicationsTab,
                            child: Text(
                              s.addPlus,
                              style: const TextStyle(
                                color: DuskColors.secondary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  return Column(
                    children: items
                        .map(
                          (DailyPreventiveItem item) => Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: _PreventiveChecklistCard(
                              item: item,
                              onToggle: () => _togglePreventiveItem(item),
                            ),
                          ),
                        )
                        .toList(growable: false),
                  );
                },
              ),

              const SizedBox(height: 4),

              // 4. Raccourci discret en bas de liste (PRN)
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(48),
                    foregroundColor: DuskColors.onSurfaceVariant,
                    side: const BorderSide(color: DuskColors.outlineVariant),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  onPressed: _openStandalonePrnSheet,
                  child: Text(
                    s.logStandalonePrn,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _PreventiveChecklistCard extends StatelessWidget {
  const _PreventiveChecklistCard({
    required this.item,
    required this.onToggle,
  });

  final DailyPreventiveItem item;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final DuskStrings s = DuskStrings.of(context);
    final bool taken = item.isTaken;
    final String medName = item.medication.dosageLabel.isEmpty
        ? item.medication.name
        : '${item.medication.name} ${item.medication.dosageLabel}';
    final String title = item.scheduledSlot == null
        ? medName
        : '$medName · ${item.scheduledSlot}';
    final String subtitle = taken && item.log != null
        ? s.takenAt(FrenchDateFormat.timeHm(item.log!.takenAt))
        : s.toTake;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: DuskColors.surfaceContainer,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: DuskColors.outlineVariant),
      ),
      child: Row(
        children: <Widget>[
          // Case à cocher circulaire 56dp
          InkWell(
            onTap: onToggle,
            borderRadius: BorderRadius.circular(9999),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              curve: Curves.easeOut,
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: taken ? DuskColors.secondary : Colors.transparent,
                border: Border.all(color: DuskColors.secondary, width: 2),
              ),
              child: taken
                  ? const Icon(
                      Icons.check,
                      size: 28,
                      color: DuskColors.onSecondary,
                    )
                  : null,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: GestureDetector(
              onTap: onToggle,
              behavior: HitTestBehavior.opaque,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: taken
                          ? DuskColors.onSurfaceVariant
                          : DuskColors.onSurface,
                      fontFeatures: const <FontFeature>[
                        FontFeature.tabularFigures(),
                      ],
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 14,
                      color: DuskColors.onSurfaceVariant,
                      fontFeatures: <FontFeature>[FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (!taken) ...<Widget>[
            const SizedBox(width: 12),
            FilledButton(
              style: FilledButton.styleFrom(
                minimumSize: const Size(64, 48),
                backgroundColor: DuskColors.secondary,
                foregroundColor: DuskColors.onSecondary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              onPressed: onToggle,
              child: Text(
                s.takenButton,
                style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _DuskPill extends StatelessWidget {
  const _DuskPill({
    required this.label,
    required this.selected,
    required this.activeColor,
    required this.activeTextColor,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final Color activeColor;
  final Color activeTextColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(9999),
      child: Container(
        constraints: const BoxConstraints(minHeight: 48),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? activeColor : DuskColors.surfaceContainerLow,
          borderRadius: BorderRadius.circular(9999),
          border: Border.all(
            color: selected ? activeColor : DuskColors.outlineVariant,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: selected ? activeTextColor : DuskColors.onSurface,
          ),
        ),
      ),
    );
  }
}
