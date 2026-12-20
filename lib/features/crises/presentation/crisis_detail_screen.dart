import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/database/database.dart';
import '../../../core/theme/dusk_theme.dart';
import '../../../core/utils/dusk_feedback.dart';
import '../../../core/utils/french_date_format.dart';
import '../../medications/application/medications_providers.dart';
import '../application/crises_providers.dart';
import '../domain/crisis_tags.dart';

enum _TimePreset { now, yesterdayEvening, custom }

/// Écran de complétion d'un brouillon 1-Tap ou de création rétroactive (backfill).
class CrisisDetailScreen extends ConsumerStatefulWidget {
  const CrisisDetailScreen({
    super.key,
    this.crisisId,
    this.initialDate,
  });

  /// ID d'une crise existante à éditer (ou `null` pour créer un backfill).
  final int? crisisId;

  /// Date pré-sélectionnée lors d'un backfill depuis le calendrier.
  final DateTime? initialDate;

  @override
  ConsumerState<CrisisDetailScreen> createState() => _CrisisDetailScreenState();
}

class _CrisisDetailScreenState extends ConsumerState<CrisisDetailScreen> {
  final TextEditingController _noteController = TextEditingController();

  late DateTime _startedAt;
  Duration? _duration;
  int? _severity;
  _TimePreset _preset = _TimePreset.now;

  /// Médicaments PRN sélectionnés pour un nouveau backfill.
  final Set<int> _selectedNewAcuteIds = <int>{};

  /// Tags rapides de déclencheurs / symptômes sélectionnés.
  final Set<String> _selectedTags = <String>{};

  /// Liens PRN existants lorsque l'on édite une crise déjà créée.
  List<CrisisMedicationDetail> _existingLinks = <CrisisMedicationDetail>[];
  bool _loading = false;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final DateTime now = DateTime.now();
    if (widget.initialDate != null) {
      final DateTime d = widget.initialDate!;
      _startedAt = DateTime(d.year, d.month, d.day, 20, 0);
      _preset = _TimePreset.custom;
    } else {
      _startedAt = now;
      _preset = _TimePreset.now;
    }
    if (widget.crisisId != null) {
      _loadExistingCrisis(widget.crisisId!);
    }
  }

  Future<void> _loadExistingCrisis(int crisisId) async {
    setState(() => _loading = true);
    final CrisisWithMedications? detail =
        await ref.read(crisisDetailProvider(crisisId).future);
    if (!mounted) {
      return;
    }
    if (detail != null) {
      final ({List<String> tags, String freeNote}) parsedNote =
          CrisisTags.parse(detail.crisis.note);
      setState(() {
        _startedAt = detail.crisis.startedAt;
        _duration = detail.duration;
        _severity = detail.crisis.severity;
        _selectedTags
          ..clear()
          ..addAll(parsedNote.tags);
        _noteController.text = parsedNote.freeNote;
        _existingLinks = detail.medications;
        _preset = _TimePreset.custom;
        _loading = false;
      });
    } else {
      setState(() => _loading = false);
    }
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  void _applyPreset(_TimePreset preset) {
    DuskFeedback.selection();
    final DateTime now = DateTime.now();
    if (preset == _TimePreset.now) {
      setState(() {
        _preset = preset;
        _startedAt = now;
        _duration = null;
      });
    } else if (preset == _TimePreset.yesterdayEvening) {
      final DateTime yesterday = now.subtract(const Duration(days: 1));
      setState(() {
        _preset = preset;
        _startedAt = DateTime(yesterday.year, yesterday.month, yesterday.day, 21, 0);
        _duration ??= const Duration(hours: 3);
      });
    } else {
      _pickCustomDateTime();
    }
  }

  Future<void> _pickCustomDateTime() async {
    final DateTime now = DateTime.now();
    final DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: _startedAt.isAfter(now) ? now : _startedAt,
      firstDate: DateTime(2020),
      lastDate: now,
    );
    if (pickedDate == null || !mounted) {
      return;
    }
    final TimeOfDay? pickedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_startedAt),
    );
    if (pickedTime == null || !mounted) {
      return;
    }
    setState(() {
      _preset = _TimePreset.custom;
      _startedAt = DateTime(
        pickedDate.year,
        pickedDate.month,
        pickedDate.day,
        pickedTime.hour,
        pickedTime.minute,
      );
    });
  }

  Future<void> _toggleAcuteMedication(Medication med) async {
    final String medLabel =
        med.dosageLabel.isEmpty ? med.name : '${med.name} ${med.dosageLabel}';
    final int? crisisId = widget.crisisId;
    if (crisisId == null) {
      final bool willSelect = !_selectedNewAcuteIds.contains(med.id);
      if (willSelect) {
        DuskFeedback.medium();
      } else {
        DuskFeedback.light();
      }
      setState(() {
        if (willSelect) {
          _selectedNewAcuteIds.add(med.id);
        } else {
          _selectedNewAcuteIds.remove(med.id);
        }
      });
      DuskFeedback.showSnackBar(
        context,
        willSelect
            ? '$medLabel sélectionné (déduit à l\'enregistrement).'
            : '$medLabel retiré.',
        isWarmAccent: !willSelect,
        duration: const Duration(seconds: 2),
      );
      return;
    }

    final CrisesController controller =
        ref.read(crisesControllerProvider.notifier);
    final CrisisMedicationDetail? existing = _existingLinks
        .where((CrisisMedicationDetail d) => d.medication.id == med.id)
        .firstOrNull;

    try {
      if (existing != null) {
        DuskFeedback.light();
        await controller.removeAcuteMedication(
          crisisEventId: crisisId,
          crisisMedicationId: existing.link.id,
        );
        await _loadExistingCrisis(crisisId);
        if (!mounted) {
          return;
        }
        DuskFeedback.showSnackBar(
          context,
          '$medLabel retiré · stock restauré.',
          isWarmAccent: true,
          duration: const Duration(seconds: 2),
        );
      } else {
        DuskFeedback.medium();
        final AttachAcuteMedicationResult attached =
            await controller.attachAcuteMedication(
          crisisEventId: crisisId,
          medicationId: med.id,
          takenAt: _startedAt,
        );
        await _loadExistingCrisis(crisisId);
        if (!mounted) {
          return;
        }
        DuskFeedback.showSnackBar(
          context,
          '$medLabel ajouté · ${FrenchDateFormat.stockNumber(attached.intakeResult.newStock)} restant(s).',
          duration: const Duration(seconds: 2),
        );
      }
    } catch (e) {
      if (mounted) {
        DuskFeedback.showSnackBar(
          context,
          'Impossible de modifier le traitement : $e',
          isWarmAccent: true,
        );
      }
    }
  }

  Future<void> _save() async {
    if (_saving) {
      return;
    }
    setState(() => _saving = true);

    final CrisesController controller =
        ref.read(crisesControllerProvider.notifier);
    final DateTime? endedAt =
        _duration == null ? null : _startedAt.add(_duration!);
    final String note = CrisisTags.format(
      tags: _selectedTags,
      freeNote: _noteController.text,
    );

    try {
      if (widget.crisisId != null) {
        await controller.completeDraftOrUpdate(
          crisisId: widget.crisisId!,
          startedAt: _startedAt,
          endedAt: endedAt,
          clearEndedAt: endedAt == null,
          severity: _severity,
          clearSeverity: _severity == null,
          isDraft: false,
          note: note,
          clearNote: note.isEmpty,
        );
      } else {
        await controller.createBackfill(
          startedAt: _startedAt,
          endedAt: endedAt,
          severity: _severity,
          note: note.isEmpty ? null : note,
          acuteMedications: _selectedNewAcuteIds
              .map(
                (int medId) => (
                  medicationId: medId,
                  dosageTaken: null,
                  takenAt: _startedAt,
                  notes: null,
                ),
              )
              .toList(growable: false),
        );
      }

      if (mounted) {
        final bool isEdit = widget.crisisId != null;
        DuskFeedback.medium();
        DuskFeedback.showSnackBar(
          context,
          isEdit ? 'Crise mise à jour.' : 'Crise enregistrée.',
        );
        Navigator.of(context).pop(true);
      }
    } catch (e) {
      if (mounted) {
        DuskFeedback.showSnackBar(
          context,
          'Erreur lors de l\'enregistrement : $e',
          isWarmAccent: true,
        );
      }
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  Future<void> _confirmDelete() async {
    final int? crisisId = widget.crisisId;
    if (crisisId == null) {
      return;
    }
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext ctx) => AlertDialog(
        backgroundColor: DuskColors.surfaceContainer,
        title: const Text(
          'Supprimer cette crise ?',
          style: TextStyle(color: DuskColors.onSurface),
        ),
        content: const Text(
          'Les prises de traitement de crise associées seront annulées et leur stock restauré.',
          style: TextStyle(color: DuskColors.onSurfaceVariant),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text(
              'Annuler',
              style: TextStyle(color: DuskColors.onSurfaceVariant),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text(
              'Supprimer',
              style: TextStyle(
                color: DuskColors.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      try {
        await ref
            .read(crisesControllerProvider.notifier)
            .deleteCrisis(crisisId, restoreAcuteStock: true);
        if (mounted) {
          DuskFeedback.medium();
          DuskFeedback.showSnackBar(
            context,
            'Crise supprimée · stock restauré.',
            isWarmAccent: true,
          );
          Navigator.of(context).pop(true);
        }
      } catch (e) {
        if (mounted) {
          DuskFeedback.showSnackBar(
            context,
            'Erreur lors de la suppression : $e',
            isWarmAccent: true,
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final AsyncValue<List<Medication>> acuteAsync =
        ref.watch(acuteMedicationsProvider);

    final Set<int> activeAcuteIds = widget.crisisId != null
        ? _existingLinks.map((CrisisMedicationDetail d) => d.medication.id).toSet()
        : _selectedNewAcuteIds;

    final String summaryLine =
        '${FrenchDateFormat.dayMonth(_startedAt)} · ${FrenchDateFormat.timeHm(_startedAt)} — '
        '${_duration == null ? 'En cours' : 'Durée : ${FrenchDateFormat.durationLabel(_duration)}'}';

    return Scaffold(
      backgroundColor: DuskColors.background,
      body: SafeArea(
        child: Column(
          children: <Widget>[
            // 1. Barre supérieure
            Container(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 12),
              decoration: const BoxDecoration(
                border: Border(
                  bottom: BorderSide(color: DuskColors.outlineVariant),
                ),
              ),
              child: Row(
                children: <Widget>[
                  InkWell(
                    onTap: () => Navigator.of(context).pop(),
                    borderRadius: BorderRadius.circular(9999),
                    child: Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        color: DuskColors.surfaceContainer,
                        shape: BoxShape.circle,
                        border: Border.all(color: DuskColors.outlineVariant),
                      ),
                      child: const Icon(
                        Icons.close,
                        color: DuskColors.onSurfaceVariant,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text(
                      'Détails de la crise',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: DuskColors.onSurface,
                      ),
                    ),
                  ),
                  if (widget.crisisId != null)
                    IconButton(
                      tooltip: 'Supprimer la crise',
                      onPressed: _confirmDelete,
                      icon: const Icon(
                        Icons.delete_outline,
                        color: DuskColors.onSurfaceVariant,
                      ),
                    ),
                ],
              ),
            ),

            // Contenu principal
            Expanded(
              child: _loading
                  ? const Center(
                      child: CircularProgressIndicator(
                        color: DuskColors.primary,
                        strokeWidth: 2,
                      ),
                    )
                  : ListView(
                      padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
                      children: <Widget>[
                        // 2. Sélecteur de temps rétroactif
                        const Text(
                          'Quand la crise a-t-elle commencé ?',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: DuskColors.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: <Widget>[
                            _PresetPill(
                              label: 'Maintenant',
                              selected: _preset == _TimePreset.now,
                              onTap: () => _applyPreset(_TimePreset.now),
                            ),
                            _PresetPill(
                              label: 'Hier soir',
                              selected: _preset == _TimePreset.yesterdayEvening,
                              onTap: () =>
                                  _applyPreset(_TimePreset.yesterdayEvening),
                            ),
                            _PresetPill(
                              label: 'Choisir date/heure',
                              selected: _preset == _TimePreset.custom,
                              onTap: () => _applyPreset(_TimePreset.custom),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 14,
                          ),
                          decoration: BoxDecoration(
                            color: DuskColors.surfaceContainer,
                            borderRadius: BorderRadius.circular(20),
                            border:
                                Border.all(color: DuskColors.outlineVariant),
                          ),
                          child: Text(
                            summaryLine,
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                              color: DuskColors.onSurface,
                              fontFeatures: <FontFeature>[
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: <Duration?>[
                            null,
                            const Duration(hours: 1),
                            const Duration(hours: 2),
                            const Duration(hours: 3),
                            const Duration(hours: 4),
                            const Duration(hours: 6),
                            const Duration(hours: 8),
                          ].map((Duration? d) {
                            final bool selected = _duration == d;
                            return _PresetPill(
                              label: FrenchDateFormat.durationLabel(d),
                              selected: selected,
                              minHeight: 44,
                              onTap: () {
                                DuskFeedback.selection();
                                setState(() => _duration = d);
                              },
                            );
                          }).toList(growable: false),
                        ),

                        const SizedBox(height: 28),

                        // 3. Intensité de la douleur
                        const Text(
                          'Intensité de la douleur',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: DuskColors.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: DuskColors.surfaceContainer,
                            borderRadius: BorderRadius.circular(20),
                            border:
                                Border.all(color: DuskColors.outlineVariant),
                          ),
                          child: Column(
                            children: <Widget>[
                              Text.rich(
                                TextSpan(
                                  children: _severity == null
                                      ? const <InlineSpan>[
                                          TextSpan(
                                            text: 'Non renseignée',
                                            style: TextStyle(
                                              color:
                                                  DuskColors.onSurfaceVariant,
                                            ),
                                          ),
                                        ]
                                      : <InlineSpan>[
                                          TextSpan(
                                            text: '$_severity / 10 — ',
                                            style: const TextStyle(
                                              color: DuskColors.onSurface,
                                            ),
                                          ),
                                          TextSpan(
                                            text: FrenchDateFormat.severityWord(
                                              _severity!,
                                            ),
                                            style: const TextStyle(
                                              color: DuskColors.primary,
                                            ),
                                          ),
                                        ],
                                ),
                                style: const TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.w700,
                                  fontFeatures: <FontFeature>[
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 12),
                              SliderTheme(
                                data: SliderTheme.of(context).copyWith(
                                  activeTrackColor: DuskColors.primary,
                                  inactiveTrackColor: DuskColors.outline,
                                  thumbColor: DuskColors.primary,
                                  trackHeight: 10,
                                  thumbShape: const RoundSliderThumbShape(
                                    enabledThumbRadius: 16,
                                  ),
                                ),
                                child: Slider(
                                  min: 1,
                                  max: 10,
                                  divisions: 9,
                                  value: (_severity ?? 5).toDouble(),
                                  onChanged: (double value) {
                                    final int rounded = value.round();
                                    if (rounded != _severity) {
                                      DuskFeedback.selection();
                                    }
                                    setState(() => _severity = rounded);
                                  },
                                ),
                              ),
                              const Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: <Widget>[
                                  Text(
                                    '1 · Légère',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: DuskColors.onSurfaceVariant,
                                    ),
                                  ),
                                  Text(
                                    '5 · Modérée',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: DuskColors.onSurfaceVariant,
                                    ),
                                  ),
                                  Text(
                                    '10 · Intense',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: DuskColors.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 28),

                        // 4. Médicament de crise pris (PRN / acute uniquement)
                        const Text(
                          'Médicament de crise pris (optionnel)',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: DuskColors.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 12),
                        acuteAsync.when(
                          loading: () => const SizedBox.shrink(),
                          error: (_, __) => const SizedBox.shrink(),
                          data: (List<Medication> acuteMeds) {
                            if (acuteMeds.isEmpty) {
                              return const Text(
                                'Aucun traitement de crise configuré.',
                                style: TextStyle(
                                  color: DuskColors.onSurfaceVariant,
                                  fontSize: 14,
                                ),
                              );
                            }
                            return Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: acuteMeds.map((Medication med) {
                                final bool selected =
                                    activeAcuteIds.contains(med.id);
                                final String label = med.dosageLabel.isEmpty
                                    ? med.name
                                    : '${med.name} ${med.dosageLabel}';
                                return InkWell(
                                  onTap: () => _toggleAcuteMedication(med),
                                  borderRadius: BorderRadius.circular(9999),
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 150),
                                    curve: Curves.easeOut,
                                    constraints:
                                        const BoxConstraints(minHeight: 56),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 18,
                                      vertical: 14,
                                    ),
                                    decoration: BoxDecoration(
                                      color: selected
                                          ? DuskColors.secondary
                                          : DuskColors.surfaceContainer,
                                      borderRadius: BorderRadius.circular(9999),
                                      border: Border.all(
                                        color: selected
                                            ? DuskColors.secondary
                                            : DuskColors.outlineVariant,
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: <Widget>[
                                        if (selected) ...<Widget>[
                                          const Icon(
                                            Icons.check,
                                            size: 18,
                                            color: DuskColors.onSecondary,
                                          ),
                                          const SizedBox(width: 6),
                                        ],
                                        Text(
                                          label,
                                          style: TextStyle(
                                            fontSize: 15,
                                            fontWeight: FontWeight.w700,
                                            color: selected
                                                ? DuskColors.onSecondary
                                                : DuskColors.onSurface,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              }).toList(growable: false),
                            );
                          },
                        ),

                        const SizedBox(height: 24),

                        // 5. Tags rapides & note libre
                        const Text(
                          'Déclencheurs & symptômes (optionnel)',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: DuskColors.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: <String>{
                            ...CrisisTags.defaultTags,
                            ..._selectedTags,
                          }.map((String tag) {
                            final bool selected = _selectedTags.contains(tag);
                            return _PresetPill(
                              label: tag,
                              selected: selected,
                              minHeight: 44,
                              onTap: () {
                                DuskFeedback.selection();
                                setState(() {
                                  if (selected) {
                                    _selectedTags.remove(tag);
                                  } else {
                                    _selectedTags.add(tag);
                                  }
                                });
                              },
                            );
                          }).toList(growable: false),
                        ),
                        const SizedBox(height: 14),
                        TextField(
                          controller: _noteController,
                          style: const TextStyle(color: DuskColors.onSurface),
                          decoration: InputDecoration(
                            hintText:
                                'Ajouter un déclencheur ou symptôme (optionnel)',
                            hintStyle: const TextStyle(
                              color: DuskColors.onSurfaceVariant,
                            ),
                            filled: true,
                            fillColor: DuskColors.surfaceContainer,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 18,
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(20),
                              borderSide: const BorderSide(
                                color: DuskColors.outlineVariant,
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(20),
                              borderSide:
                                  const BorderSide(color: DuskColors.outline),
                            ),
                          ),
                        ),
                      ],
                    ),
            ),

            // 6. Bouton d'action pleine largeur (60dp)
            Container(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
              decoration: const BoxDecoration(
                color: DuskColors.background,
                border: Border(
                  top: BorderSide(color: DuskColors.outlineVariant),
                ),
              ),
              child: SizedBox(
                width: double.infinity,
                height: 60,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: DuskColors.primary,
                    foregroundColor: DuskColors.onPrimary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),
                  ),
                  onPressed: _saving ? null : _save,
                  child: const Text(
                    'Enregistrer',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PresetPill extends StatelessWidget {
  const _PresetPill({
    required this.label,
    required this.selected,
    required this.onTap,
    this.minHeight = 56,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final double minHeight;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(9999),
      child: Container(
        constraints: BoxConstraints(minHeight: minHeight),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: selected
              ? DuskColors.surfaceContainerHigh
              : DuskColors.surfaceContainer,
          borderRadius: BorderRadius.circular(9999),
          border: Border.all(
            color: selected ? DuskColors.outline : DuskColors.outlineVariant,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color:
                selected ? DuskColors.onSurface : DuskColors.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}
