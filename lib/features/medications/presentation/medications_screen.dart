import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/database/database.dart';
import '../../../core/l10n/dusk_strings.dart';
import '../../../core/notifications/notification_providers.dart';
import '../../../core/theme/dusk_theme.dart';
import '../../../core/utils/dusk_feedback.dart';
import '../../../core/utils/french_date_format.dart';
import '../application/medications_providers.dart';

class MedicationsScreen extends ConsumerWidget {
  const MedicationsScreen({super.key});

  static String _formatTimeOfDay(TimeOfDay time) {
    final String hh = time.hour.toString().padLeft(2, '0');
    final String mm = time.minute.toString().padLeft(2, '0');
    return '$hh:$mm';
  }

  Future<void> _openMedicationFormSheet(
    BuildContext context,
    WidgetRef ref, {
    Medication? existing,
  }) async {
    final DuskStrings s = DuskStrings.of(context);
    final bool isEdit = existing != null;
    final TextEditingController nameCtrl =
        TextEditingController(text: existing?.name ?? '');
    final TextEditingController dosageCtrl =
        TextEditingController(text: existing?.dosageLabel ?? '');
    final TextEditingController stockCtrl = TextEditingController(
      text: existing == null
          ? '30'
          : FrenchDateFormat.stockNumber(
              existing.currentStock,
              isEnglish: s.isEn,
            ),
    );
    final TextEditingController thresholdCtrl = TextEditingController(
      text: '${existing?.refillThreshold ?? 5}',
    );

    MedicationType selectedType = existing?.type ?? MedicationType.preventive;
    double defaultDose = existing?.defaultDose ?? 1.0;
    bool reminderEnabled =
        existing?.reminderEnabled ?? (selectedType == MedicationType.preventive);
    final List<String> reminderSlots = existing != null
        ? List<String>.from(existing.reminderTimes)
        : <String>['08:00'];

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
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
                padding: EdgeInsets.fromLTRB(
                  20,
                  20,
                  20,
                  MediaQuery.of(ctx).viewInsets.bottom + 20,
                ),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      Text(
                        isEdit
                            ? s.editMedicationTitle
                            : s.addMedicationTitle,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: DuskColors.onSurface,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: _TypeToggleButton(
                              label: s.preventiveType,
                              selected:
                                  selectedType == MedicationType.preventive,
                              activeColor: DuskColors.secondary,
                              onTap: () {
                                DuskFeedback.selection();
                                setSheetState(() {
                                  selectedType = MedicationType.preventive;
                                  if (reminderSlots.isEmpty) {
                                    reminderSlots.add('08:00');
                                  }
                                });
                              },
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _TypeToggleButton(
                              label: s.acuteType,
                              selected: selectedType == MedicationType.acute,
                              activeColor: DuskColors.primary,
                              onTap: () {
                                DuskFeedback.selection();
                                setSheetState(() {
                                  selectedType = MedicationType.acute;
                                  reminderEnabled = false;
                                });
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      _DuskInput(
                        controller: nameCtrl,
                        label: s.medNameLabel,
                        hint: selectedType == MedicationType.preventive
                            ? 'Ex: Propranolol'
                            : 'Ex: Sumatriptan',
                      ),
                      const SizedBox(height: 10),
                      _DuskInput(
                        controller: dosageCtrl,
                        label: s.dosageOptionalLabel,
                        hint: 'Ex: 40 mg',
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: _DuskInput(
                              controller: stockCtrl,
                              label: isEdit
                                  ? s.currentStockLabel
                                  : s.initialStockLabel,
                              hint: '30',
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                decimal: true,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _DuskInput(
                              controller: thresholdCtrl,
                              label: s.alertThresholdLabel,
                              hint: '5',
                              keyboardType: TextInputType.number,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: <Widget>[
                          Text(
                            s.dosePerIntake,
                            style: const TextStyle(
                              fontSize: 13,
                              color: DuskColors.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(width: 10),
                          for (final double d in const <double>[0.5, 1.0, 2.0])
                            Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: ChoiceChip(
                                label: Text(
                                  FrenchDateFormat.stockNumber(
                                    d,
                                    isEnglish: s.isEn,
                                  ),
                                ),
                                selected: defaultDose == d,
                                selectedColor: DuskColors.surfaceContainerHigh,
                                backgroundColor: DuskColors.surfaceContainerLow,
                                labelStyle: const TextStyle(
                                  color: DuskColors.onSurface,
                                  fontWeight: FontWeight.w700,
                                ),
                                onSelected: (_) {
                                  DuskFeedback.selection();
                                  setSheetState(() => defaultDose = d);
                                },
                              ),
                            ),
                        ],
                      ),
                      if (selectedType ==
                          MedicationType.preventive) ...<Widget>[
                        const SizedBox(height: 12),
                        Text(
                          s.dailyReminderTimes,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: DuskColors.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: <Widget>[
                            ...reminderSlots.map(
                              (String slot) => InputChip(
                                label: Text(
                                  slot,
                                  style: const TextStyle(
                                    color: DuskColors.onSurface,
                                    fontWeight: FontWeight.w700,
                                    fontFeatures: <FontFeature>[
                                      FontFeature.tabularFigures(),
                                    ],
                                  ),
                                ),
                                backgroundColor:
                                    DuskColors.surfaceContainerHigh,
                                deleteIconColor: DuskColors.onSurfaceVariant,
                                onDeleted: () {
                                  DuskFeedback.light();
                                  setSheetState(
                                    () => reminderSlots.remove(slot),
                                  );
                                },
                              ),
                            ),
                            ActionChip(
                              avatar: const Icon(
                                Icons.add,
                                size: 18,
                                color: DuskColors.secondary,
                              ),
                              label: Text(
                                s.addReminderTime,
                                style: const TextStyle(
                                  color: DuskColors.secondary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              backgroundColor: DuskColors.surfaceContainerLow,
                              side: const BorderSide(
                                color: DuskColors.outlineVariant,
                              ),
                              onPressed: () async {
                                final TimeOfDay? picked = await showTimePicker(
                                  context: ctx,
                                  initialTime:
                                      const TimeOfDay(hour: 20, minute: 0),
                                );
                                if (picked == null) {
                                  return;
                                }
                                final String formatted =
                                    _formatTimeOfDay(picked);
                                DuskFeedback.selection();
                                setSheetState(() {
                                  if (!reminderSlots.contains(formatted)) {
                                    reminderSlots.add(formatted);
                                    reminderSlots.sort();
                                  }
                                });
                              },
                            ),
                          ],
                        ),
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(
                            s.enableAntiDozeReminders,
                            style: const TextStyle(
                              fontSize: 14,
                              color: DuskColors.onSurface,
                            ),
                          ),
                          activeThumbColor: DuskColors.secondary,
                          value: reminderEnabled,
                          onChanged: (bool v) {
                            DuskFeedback.selection();
                            setSheetState(() => reminderEnabled = v);
                          },
                        ),
                      ],
                      const SizedBox(height: 16),
                      SizedBox(
                        height: 56,
                        child: FilledButton(
                          style: FilledButton.styleFrom(
                            backgroundColor:
                                selectedType == MedicationType.preventive
                                    ? DuskColors.secondary
                                    : DuskColors.primary,
                            foregroundColor: DuskColors.onSecondary,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          onPressed: () async {
                            final String name = nameCtrl.text.trim();
                            if (name.isEmpty) {
                              return;
                            }
                            final double stock = double.tryParse(
                                  stockCtrl.text.replaceAll(',', '.'),
                                ) ??
                                0.0;
                            final int threshold =
                                int.tryParse(thresholdCtrl.text) ?? 5;
                            final List<String> slots =
                                selectedType == MedicationType.preventive
                                    ? List<String>.unmodifiable(reminderSlots)
                                    : const <String>[];
                            final bool effectiveReminder =
                                selectedType == MedicationType.preventive &&
                                    reminderEnabled &&
                                    slots.isNotEmpty;

                            final MedicationsController controller = ref.read(
                              medicationsControllerProvider.notifier,
                            );

                            final Medication saved;
                            if (isEdit) {
                              saved = await controller.updateMedication(
                                medicationId: existing.id,
                                name: name,
                                dosageLabel: dosageCtrl.text.trim(),
                                type: selectedType,
                                defaultDose: defaultDose,
                                currentStock: stock,
                                refillThreshold: threshold,
                                reminderTimes: slots,
                                reminderEnabled: effectiveReminder,
                              );
                            } else {
                              saved = await controller.createMedication(
                                name: name,
                                dosageLabel: dosageCtrl.text.trim(),
                                type: selectedType,
                                defaultDose: defaultDose,
                                currentStock: stock,
                                initialBoxSize: stock > 0 ? stock : null,
                                refillThreshold: threshold,
                                reminderTimes: slots,
                                reminderEnabled: effectiveReminder,
                              );
                            }

                            await ref
                                .read(notificationServiceProvider)
                                .schedulePreventiveMedication(saved);

                            if (ctx.mounted) {
                              Navigator.of(ctx).pop();
                            }
                            DuskFeedback.medium();
                            if (context.mounted) {
                              DuskFeedback.showSnackBar(
                                context,
                                isEdit
                                    ? s.medUpdated(saved.name)
                                    : s.medAdded(saved.name),
                              );
                            }
                          },
                          child: Text(
                            isEdit ? s.saveChanges : s.save,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                      if (isEdit) ...<Widget>[
                        const SizedBox(height: 10),
                        SizedBox(
                          height: 48,
                          child: OutlinedButton(
                            style: OutlinedButton.styleFrom(
                              foregroundColor: DuskColors.primary,
                              side: const BorderSide(
                                color: DuskColors.outlineVariant,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            onPressed: () async {
                              final bool? confirmed = await showDialog<bool>(
                                context: ctx,
                                builder: (BuildContext dlg) => AlertDialog(
                                  backgroundColor: DuskColors.surfaceContainer,
                                  title: Text(
                                    s.archiveMedQuestion(existing.name),
                                    style: const TextStyle(
                                      color: DuskColors.onSurface,
                                    ),
                                  ),
                                  content: Text(
                                    s.archiveMedBody,
                                    style: const TextStyle(
                                      color: DuskColors.onSurfaceVariant,
                                    ),
                                  ),
                                  actions: <Widget>[
                                    TextButton(
                                      onPressed: () =>
                                          Navigator.of(dlg).pop(false),
                                      child: Text(
                                        s.cancel,
                                        style: const TextStyle(
                                          color: DuskColors.onSurfaceVariant,
                                        ),
                                      ),
                                    ),
                                    TextButton(
                                      onPressed: () =>
                                          Navigator.of(dlg).pop(true),
                                      child: Text(
                                        s.archive,
                                        style: const TextStyle(
                                          color: DuskColors.primary,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                              if (confirmed != true) {
                                return;
                              }
                              await ref
                                  .read(medicationsControllerProvider.notifier)
                                  .archiveMedication(existing.id);
                              await ref
                                  .read(notificationServiceProvider)
                                  .cancelMedicationReminders(existing.id);
                              if (ctx.mounted) {
                                Navigator.of(ctx).pop();
                              }
                              DuskFeedback.medium();
                              if (context.mounted) {
                                DuskFeedback.showSnackBar(
                                  context,
                                  s.medArchived(existing.name),
                                  isWarmAccent: true,
                                );
                              }
                            },
                            child: Text(
                              s.archiveThisMed,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );

    nameCtrl.dispose();
    dosageCtrl.dispose();
    stockCtrl.dispose();
    thresholdCtrl.dispose();
  }

  Future<void> _openRefillDialog(
    BuildContext context,
    WidgetRef ref,
    Medication med,
  ) async {
    final DuskStrings s = DuskStrings.of(context);
    final double defaultAdd =
        (med.initialBoxSize != null && med.initialBoxSize! > 0)
            ? med.initialBoxSize!
            : (med.type == MedicationType.acute ? 6.0 : 30.0);
    final TextEditingController ctrl = TextEditingController(
      text: FrenchDateFormat.stockNumber(defaultAdd, isEnglish: s.isEn),
    );

    await showDialog<void>(
      context: context,
      builder: (BuildContext ctx) => AlertDialog(
        backgroundColor: DuskColors.surfaceContainer,
        title: Text(
          s.refillTitle(med.name),
          style: const TextStyle(color: DuskColors.onSurface),
        ),
        content: TextField(
          controller: ctrl,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          style: const TextStyle(color: DuskColors.onSurface),
          decoration: InputDecoration(
            labelText: s.quantityAddedLabel,
            labelStyle: const TextStyle(color: DuskColors.onSurfaceVariant),
          ),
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
              final double? amount =
                  double.tryParse(ctrl.text.replaceAll(',', '.'));
              if (amount == null || amount <= 0) {
                return;
              }
              final Medication refilled = await ref
                  .read(medicationsControllerProvider.notifier)
                  .refillStock(medicationId: med.id, amountAdded: amount);
              if (ctx.mounted) {
                Navigator.of(ctx).pop();
              }
              DuskFeedback.medium();
              if (context.mounted) {
                DuskFeedback.showSnackBar(
                  context,
                  s.stockRefilled(
                    med.name,
                    FrenchDateFormat.stockNumber(
                      refilled.currentStock,
                      isEnglish: s.isEn,
                    ),
                  ),
                );
              }
            },
            child: Text(
              s.add,
              style: const TextStyle(
                color: DuskColors.secondary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
    ctrl.dispose();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final DuskStrings s = DuskStrings.of(context);
    final AsyncValue<List<Medication>> preventiveAsync =
        ref.watch(preventiveMedicationsProvider);
    final AsyncValue<List<Medication>> acuteAsync =
        ref.watch(acuteMedicationsProvider);

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 28),
      children: <Widget>[
        // 1. En-tête
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[
            Expanded(
              child: Text(
                s.myMedicationsTitle,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w700,
                  color: DuskColors.onSurface,
                ),
              ),
            ),
            const SizedBox(width: 12),
            OutlinedButton(
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(0, 48),
                backgroundColor: DuskColors.surfaceContainer,
                foregroundColor: DuskColors.onSurface,
                side: const BorderSide(color: DuskColors.outlineVariant),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              onPressed: () => _openMedicationFormSheet(context, ref),
              child: Text(
                s.addPlus,
                style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),

        // 2. Section 1 : Traitement de fond (quotidien)
        Text(
          s.preventiveSectionTitle,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: DuskColors.secondary,
          ),
        ),
        const SizedBox(height: 12),
        preventiveAsync.when(
          loading: () => const SizedBox.shrink(),
          error: (Object err, StackTrace _) => Text(
            s.genericError(err),
            style: const TextStyle(color: DuskColors.onSurfaceVariant),
          ),
          data: (List<Medication> meds) {
            if (meds.isEmpty) {
              return _EmptySectionCard(
                message: s.noPreventiveSaved,
              );
            }
            return Column(
              children: meds
                  .map(
                    (Medication m) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _MedicationStockCard(
                        medication: m,
                        onEdit: () =>
                            _openMedicationFormSheet(context, ref, existing: m),
                        onRefill: () => _openRefillDialog(context, ref, m),
                      ),
                    ),
                  )
                  .toList(growable: false),
            );
          },
        ),

        const SizedBox(height: 24),

        // 3. Section 2 : Traitements de crise (si besoin / PRN)
        Text(
          s.acuteSectionTitle,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: DuskColors.primary,
          ),
        ),
        const SizedBox(height: 12),
        acuteAsync.when(
          loading: () => const SizedBox.shrink(),
          error: (Object err, StackTrace _) => Text(
            s.genericError(err),
            style: const TextStyle(color: DuskColors.onSurfaceVariant),
          ),
          data: (List<Medication> meds) {
            if (meds.isEmpty) {
              return _EmptySectionCard(
                message: s.noAcuteSaved,
              );
            }
            return Column(
              children: meds
                  .map(
                    (Medication m) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _MedicationStockCard(
                        medication: m,
                        onEdit: () =>
                            _openMedicationFormSheet(context, ref, existing: m),
                        onRefill: () => _openRefillDialog(context, ref, m),
                      ),
                    ),
                  )
                  .toList(growable: false),
            );
          },
        ),

        const SizedBox(height: 12),
        Text(
          s.preventiveSeparationHint,
          style: const TextStyle(
            fontSize: 14,
            color: DuskColors.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _MedicationStockCard extends StatelessWidget {
  const _MedicationStockCard({
    required this.medication,
    required this.onEdit,
    required this.onRefill,
  });

  final Medication medication;
  final VoidCallback onEdit;
  final VoidCallback onRefill;

  @override
  Widget build(BuildContext context) {
    final DuskStrings s = DuskStrings.of(context);
    final bool isLowStock =
        medication.currentStock <= medication.refillThreshold;
    final double maxRef =
        (medication.initialBoxSize != null && medication.initialBoxSize! > 0)
            ? medication.initialBoxSize!
            : (medication.currentStock > 0 ? medication.currentStock : 1.0);
    final double ratio = (medication.currentStock / maxRef).clamp(0.0, 1.0);
    final String title = medication.dosageLabel.isEmpty
        ? medication.name
        : '${medication.name} ${medication.dosageLabel}';
    final String schedule = medication.type == MedicationType.preventive
        ? (medication.reminderTimes.isEmpty
            ? s.dailyIntakeLabel
            : s.everyDayAt(medication.reminderTimes.join(' · ')))
        : s.asNeededCrisis;
    final String stockNum =
        FrenchDateFormat.stockNumber(medication.currentStock, isEnglish: s.isEn);
    final String stockText = isLowStock
        ? s.lowStockLabel(stockNum, medication.unitLabel)
        : s.stockRemainingLabel(stockNum, medication.unitLabel);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: DuskColors.surfaceContainer,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: DuskColors.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: DuskColors.onSurface,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      schedule,
                      style: const TextStyle(
                        fontSize: 14,
                        color: DuskColors.onSurfaceVariant,
                        fontFeatures: <FontFeature>[
                          FontFeature.tabularFigures(),
                        ],
                      ),
                    ),
                    if (medication.type == MedicationType.preventive &&
                        medication.reminderEnabled) ...<Widget>[
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: DuskColors.secondaryContainer,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          s.criticalReminderActive,
                          style: const TextStyle(
                            fontSize: 12,
                            color: DuskColors.onSecondaryContainer,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Tooltip(
                message: s.editTooltip(medication.name),
                child: InkWell(
                  onTap: onEdit,
                  borderRadius: BorderRadius.circular(9999),
                  child: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: DuskColors.surfaceContainerHigh,
                      shape: BoxShape.circle,
                      border: Border.all(color: DuskColors.outlineVariant),
                    ),
                    child: const Icon(
                      Icons.edit_outlined,
                      size: 20,
                      color: DuskColors.onSurfaceVariant,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(9999),
            child: LinearProgressIndicator(
              value: ratio,
              minHeight: 8,
              backgroundColor: DuskColors.surfaceContainerHigh,
              valueColor: AlwaysStoppedAnimation<Color>(
                isLowStock ? DuskColors.primary : DuskColors.secondary,
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            stockText,
            style: TextStyle(
              fontSize: isLowStock ? 13 : 14,
              fontWeight: isLowStock ? FontWeight.w700 : FontWeight.w400,
              color: isLowStock
                  ? DuskColors.primary
                  : DuskColors.onSurfaceVariant,
              fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(height: 12),
          OutlinedButton(
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(48),
              foregroundColor: DuskColors.onSurface,
              side: const BorderSide(color: DuskColors.outlineVariant),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            onPressed: onRefill,
            child: Text(
              s.refillStockButton,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptySectionCard extends StatelessWidget {
  const _EmptySectionCard({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: DuskColors.surfaceContainer,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: DuskColors.outlineVariant),
      ),
      child: Text(
        message,
        style: const TextStyle(
          fontSize: 14,
          color: DuskColors.onSurfaceVariant,
        ),
      ),
    );
  }
}

class _TypeToggleButton extends StatelessWidget {
  const _TypeToggleButton({
    required this.label,
    required this.selected,
    required this.activeColor,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final Color activeColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        constraints: const BoxConstraints(minHeight: 48),
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? activeColor : DuskColors.surfaceContainerLow,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? activeColor : DuskColors.outlineVariant,
          ),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: selected ? DuskColors.onPrimary : DuskColors.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}

class _DuskInput extends StatelessWidget {
  const _DuskInput({
    required this.controller,
    required this.label,
    required this.hint,
    this.keyboardType,
  });

  final TextEditingController controller;
  final String label;
  final String hint;
  final TextInputType? keyboardType;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      style: const TextStyle(color: DuskColors.onSurface),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        labelStyle: const TextStyle(color: DuskColors.onSurfaceVariant),
        hintStyle: const TextStyle(color: DuskColors.onSurfaceVariant),
        filled: true,
        fillColor: DuskColors.surfaceContainerLow,
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: DuskColors.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: DuskColors.outline),
        ),
      ),
    );
  }
}
