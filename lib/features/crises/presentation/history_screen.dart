import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/database/database.dart';
import '../../../core/l10n/dusk_strings.dart';
import '../../../core/theme/dusk_theme.dart';
import '../../../core/utils/dusk_feedback.dart';
import '../../../core/utils/french_date_format.dart';
import '../application/crises_providers.dart';
import '../domain/crisis_calendar_day.dart';
import 'crisis_detail_screen.dart';

class HistoryScreen extends ConsumerStatefulWidget {
  const HistoryScreen({super.key});

  @override
  ConsumerState<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends ConsumerState<HistoryScreen> {
  late int _year;
  late int _month;
  late int _selectedDay;

  @override
  void initState() {
    super.initState();
    final DateTime now = DateTime.now();
    _year = now.year;
    _month = now.month;
    _selectedDay = now.day;
  }

  void _changeMonth(int delta) {
    DuskFeedback.selection();
    final DateTime next = DateTime(_year, _month + delta, 1);
    setState(() {
      _year = next.year;
      _month = next.month;
      _selectedDay = 1;
    });
  }

  Future<void> _openBackfillForSelectedDay() async {
    final DateTime target = DateTime(_year, _month, _selectedDay);
    final bool? saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => CrisisDetailScreen(initialDate: target),
      ),
    );
    if (saved == true) {
      ref.invalidate(
        monthlyCalendarSummaryProvider(year: _year, month: _month),
      );
    }
  }

  Future<void> _openEditCrisis(int crisisId) async {
    final bool? saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => CrisisDetailScreen(crisisId: crisisId),
      ),
    );
    if (saved == true) {
      ref.invalidate(
        monthlyCalendarSummaryProvider(year: _year, month: _month),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final DuskStrings s = DuskStrings.of(context);
    final AsyncValue<Map<int, CrisisCalendarDay>> summaryAsync =
        ref.watch(monthlyCalendarSummaryProvider(year: _year, month: _month));
    final AsyncValue<List<CrisisEvent>> crisesAsync =
        ref.watch(crisesForMonthProvider(year: _year, month: _month));

    final int crisisDaysCount = summaryAsync.maybeWhen(
      data: (Map<int, CrisisCalendarDay> map) =>
          map.values.where((CrisisCalendarDay d) => d.hasCrisis).length,
      orElse: () => 0,
    );

    final String selectedLabel = FrenchDateFormat.dayMonth(
      DateTime(_year, _month, _selectedDay),
      isEnglish: s.isEn,
    );

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 28),
      children: <Widget>[
        // 1. En-tête : sélecteur de mois + résumé sobre
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[
            _RoundIconButton(
              icon: Icons.chevron_left,
              tooltip: s.previousMonth,
              onTap: () => _changeMonth(-1),
            ),
            Text(
              FrenchDateFormat.monthYear(_year, _month, isEnglish: s.isEn),
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: DuskColors.onSurface,
              ),
            ),
            _RoundIconButton(
              icon: Icons.chevron_right,
              tooltip: s.nextMonth,
              onTap: () => _changeMonth(1),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          s.crisisDaysThisMonth(crisisDaysCount),
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 14,
            color: DuskColors.onSurfaceVariant,
            fontFeatures: <FontFeature>[FontFeature.tabularFigures()],
          ),
        ),
        const SizedBox(height: 16),

        // 2. Vue Calendrier mensuel minimaliste
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: DuskColors.surfaceContainer,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: DuskColors.outlineVariant),
          ),
          child: Column(
            children: <Widget>[
              Row(
                children: s.weekdayLetters
                    .map(_WeekdayHeader.new)
                    .toList(growable: false),
              ),
              const SizedBox(height: 10),
              summaryAsync.when(
                loading: () => const Padding(
                  padding: EdgeInsets.symmetric(vertical: 32),
                  child: CircularProgressIndicator(
                    color: DuskColors.secondary,
                    strokeWidth: 2,
                  ),
                ),
                error: (Object err, StackTrace _) => Text(
                  s.calendarError(err),
                  style: const TextStyle(color: DuskColors.onSurfaceVariant),
                ),
                data: (Map<int, CrisisCalendarDay> daysMap) =>
                    _buildCalendarGrid(daysMap),
              ),
              const SizedBox(height: 12),
              const Divider(color: DuskColors.outlineVariant, height: 1),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  _LegendDot(
                    fill: DuskColors.surfaceContainerHigh,
                    border: DuskColors.outlineVariant,
                    label: s.legendCalm,
                  ),
                  const SizedBox(width: 16),
                  _LegendDot(
                    fill: DuskColors.secondary,
                    border: DuskColors.secondary,
                    label: s.legendPreventive,
                    small: true,
                  ),
                  const SizedBox(width: 16),
                  _LegendDot(
                    fill: const Color(0x80D17B54),
                    border: DuskColors.primary,
                    label: s.legendCrisis,
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // 3. Bouton contextuel backfill
        SizedBox(
          width: double.infinity,
          child: OutlinedButton(
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(48),
              foregroundColor: DuskColors.onSurface,
              side: const BorderSide(color: DuskColors.outlineVariant),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            onPressed: _openBackfillForSelectedDay,
            child: Text(
              s.addMissedCrisis(selectedLabel),
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
            ),
          ),
        ),
        const SizedBox(height: 24),

        // 4. Chronologie verticale (startedAt DESC)
        Text(
          s.recentEvents,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: DuskColors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 12),
        crisesAsync.when(
          loading: () => const SizedBox.shrink(),
          error: (Object err, StackTrace _) => Text(
            s.historyError(err),
            style: const TextStyle(color: DuskColors.onSurfaceVariant),
          ),
          data: (List<CrisisEvent> crises) {
            if (crises.isEmpty) {
              return Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: DuskColors.surfaceContainer,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: DuskColors.outlineVariant),
                ),
                child: Text(
                  s.noCrisesThisMonth,
                  style: const TextStyle(
                    fontSize: 14,
                    color: DuskColors.onSurfaceVariant,
                  ),
                ),
              );
            }

            return Column(
              children: crises.map((CrisisEvent crisis) {
                final Duration? dur = crisis.endedAt?.difference(crisis.startedAt);
                final String sevLabel = crisis.severity == null
                    ? (crisis.isDraft ? s.draftLabel : s.crisisLabel)
                    : s.crisisWithSeverity(crisis.severity!);
                final String details = <String>[
                  FrenchDateFormat.timeHm(crisis.startedAt),
                  if (dur != null)
                    s.durationPrefix(
                      FrenchDateFormat.durationLabel(dur, isEnglish: s.isEn),
                    ),
                  if (crisis.note != null && crisis.note!.isNotEmpty)
                    crisis.note!,
                ].join(' · ');

                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: DuskColors.surfaceContainer,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: DuskColors.outlineVariant),
                    ),
                    child: Row(
                      children: <Widget>[
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text.rich(
                                TextSpan(
                                  children: <InlineSpan>[
                                    TextSpan(
                                      text:
                                          '${FrenchDateFormat.dayMonth(crisis.startedAt, isEnglish: s.isEn)} · ',
                                      style: const TextStyle(
                                        color: DuskColors.onSurface,
                                      ),
                                    ),
                                    TextSpan(
                                      text: sevLabel,
                                      style: const TextStyle(
                                        color: DuskColors.primary,
                                      ),
                                    ),
                                  ],
                                ),
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  fontFeatures: <FontFeature>[
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                details,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 14,
                                  color: DuskColors.onSurfaceVariant,
                                  fontFeatures: <FontFeature>[
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        _RoundIconButton(
                          icon: Icons.edit_outlined,
                          tooltip: s.edit,
                          onTap: () => _openEditCrisis(crisis.id),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(growable: false),
            );
          },
        ),
      ],
    );
  }

  Widget _buildCalendarGrid(Map<int, CrisisCalendarDay> daysMap) {
    final DateTime firstOfMonth = DateTime(_year, _month, 1);
    final int leadingEmpty = firstOfMonth.weekday - 1;
    final int daysInMonth = daysMap.length;
    final int totalCells = leadingEmpty + daysInMonth;

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: totalCells,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 7,
        mainAxisSpacing: 6,
        crossAxisSpacing: 4,
        childAspectRatio: 0.85,
      ),
      itemBuilder: (BuildContext context, int index) {
        if (index < leadingEmpty) {
          return const SizedBox.shrink();
        }
        final int dayNum = index - leadingEmpty + 1;
        final CrisisCalendarDay? dayData = daysMap[dayNum];
        final bool isSelected = dayNum == _selectedDay;
        final bool hasCrisis = dayData?.hasCrisis ?? false;
        final bool hasPreventive = (dayData?.preventiveTakenCount ?? 0) > 0;

        Color circleBg = DuskColors.surfaceContainerHigh;
        Color circleBorder = DuskColors.outlineVariant;
        if (hasCrisis) {
          final int sev = dayData?.maxSeverity ?? 5;
          final double alpha = sev >= 7 ? 0.50 : 0.30;
          circleBg = DuskColors.primary.withValues(alpha: alpha);
          circleBorder = DuskColors.primary;
        }

        return InkWell(
          onTap: () {
            DuskFeedback.selection();
            setState(() => _selectedDay = dayNum);
          },
          borderRadius: BorderRadius.circular(12),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: circleBg,
                  border: Border.all(
                    color: isSelected ? DuskColors.onSurface : circleBorder,
                    width: isSelected ? 2 : 1,
                  ),
                ),
                alignment: Alignment.center,
                child: Text(
                  '$dayNum',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: DuskColors.onSurface,
                    fontFeatures: <FontFeature>[FontFeature.tabularFigures()],
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: hasPreventive
                      ? DuskColors.secondary
                      : Colors.transparent,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _RoundIconButton extends StatelessWidget {
  const _RoundIconButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(9999),
        child: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: DuskColors.surfaceContainerHigh,
            shape: BoxShape.circle,
            border: Border.all(color: DuskColors.outlineVariant),
          ),
          child: Icon(icon, size: 22, color: DuskColors.onSurfaceVariant),
        ),
      ),
    );
  }
}

class _WeekdayHeader extends StatelessWidget {
  const _WeekdayHeader(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Text(
        label,
        textAlign: TextAlign.center,
        style: const TextStyle(
          fontSize: 12,
          color: DuskColors.onSurfaceVariant,
        ),
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({
    required this.fill,
    required this.border,
    required this.label,
    this.small = false,
  });

  final Color fill;
  final Color border;
  final String label;
  final bool small;

  @override
  Widget build(BuildContext context) {
    final double size = small ? 8 : 10;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: fill,
            border: Border.all(color: border),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: DuskColors.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
