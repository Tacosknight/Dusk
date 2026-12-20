import 'dart:io';

import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../domain/medical_report_models.dart';

/// Génère une synthèse médicale A4 sur **1 seule page** (fond blanc, texte noir)
/// avec police Unicode embarquée *Atkinson Hyperlegible* pour l'impression en
/// cabinet médical / neurologie.
class MedicalPdfGenerator {
  const MedicalPdfGenerator();

  static const String _regularFontAsset =
      'assets/fonts/AtkinsonHyperlegible-Regular.ttf';
  static const String _boldFontAsset =
      'assets/fonts/AtkinsonHyperlegible-Bold.ttf';

  /// Nombre maximal de crises affichées dans le tableau condensé pour garantir
  /// la tenue stricte sur 1 page A4 sans débordement.
  static const int maxCondensedCrisisRows = 16;

  static Future<pw.Font?> _loadTtf(String assetPath) async {
    try {
      final ByteData data = await rootBundle.load(assetPath);
      return pw.Font.ttf(data);
    } catch (_) {
      // Fallback en test unitaire pur (sans binding Flutter / rootBundle).
      try {
        final File file = File(assetPath);
        if (await file.exists()) {
          final Uint8List bytes = await file.readAsBytes();
          return pw.Font.ttf(ByteData.sublistView(bytes));
        }
      } catch (_) {
        // Fallback Helvetica par défaut si la police n'est pas disponible.
      }
    }
    return null;
  }

  static String _formatDate(DateTime dt) {
    final String dd = dt.day.toString().padLeft(2, '0');
    final String mm = dt.month.toString().padLeft(2, '0');
    return '$dd/$mm/${dt.year}';
  }

  static String _formatShortDateTime(DateTime dt) {
    final String dd = dt.day.toString().padLeft(2, '0');
    final String mm = dt.month.toString().padLeft(2, '0');
    final String hh = dt.hour.toString().padLeft(2, '0');
    final String min = dt.minute.toString().padLeft(2, '0');
    return '$dd/$mm $hh:$min';
  }

  static String _formatDuration(Duration? duration) {
    if (duration == null) {
      return '—';
    }
    final int hours = duration.inHours;
    final int mins = duration.inMinutes.remainder(60);
    if (hours == 0) {
      return '${mins}m';
    }
    if (mins == 0) {
      return '${hours}h';
    }
    return '${hours}h${mins.toString().padLeft(2, '0')}';
  }

  static String _formatDecimal(double value, {bool isEnglish = false}) {
    final String fixed = value.toStringAsFixed(1);
    return isEnglish ? fixed : fixed.replaceAll('.', ',');
  }

  static String _formatUnits(double value, {bool isEnglish = false}) {
    if (value == value.roundToDouble()) {
      return value.toInt().toString();
    }
    return isEnglish
        ? value.toString()
        : value.toString().replaceAll('.', ',');
  }

  static String _truncate(String? text, {int maxChars = 42}) {
    if (text == null || text.trim().isEmpty) {
      return '—';
    }
    final String clean = text.trim().replaceAll(RegExp(r'\s+'), ' ');
    if (clean.length <= maxChars) {
      return clean;
    }
    return '${clean.substring(0, maxChars - 1)}…';
  }

  /// Construit les octets PDF A4 (strictement 1 page, accents Unicode natifs).
  Future<Uint8List> generate(
    MedicalReportData data, {
    bool isEnglish = false,
  }) async {
    final pw.Font? regularFont = await _loadTtf(_regularFontAsset);
    final pw.Font? boldFont = await _loadTtf(_boldFontAsset);

    final pw.ThemeData? pdfTheme = regularFont != null
        ? pw.ThemeData.withFont(
            base: regularFont,
            bold: boldFont ?? regularFont,
          )
        : null;

    final pw.Document doc = pw.Document(
      title: isEnglish
          ? 'Dusk — Medical Consultation Summary'
          : 'Dusk — Synthèse de consultation médicale',
      author: 'Dusk',
      theme: pdfTheme,
    );

    final pw.TextStyle titleStyle = pw.TextStyle(
      fontSize: 15,
      fontWeight: pw.FontWeight.bold,
      color: PdfColors.black,
    );
    final pw.TextStyle sectionStyle = pw.TextStyle(
      fontSize: 10,
      fontWeight: pw.FontWeight.bold,
      color: PdfColors.black,
    );
    const pw.TextStyle bodyStyle = pw.TextStyle(
      fontSize: 8.5,
      color: PdfColors.black,
    );
    const pw.TextStyle mutedStyle = pw.TextStyle(
      fontSize: 7.5,
      color: PdfColors.grey700,
    );

    final List<CrisisReportRow> displayedRows =
        data.crisisRows.take(maxCondensedCrisisRows).toList(growable: false);
    final int hiddenRowsCount = data.crisisRows.length - displayedRows.length;

    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.symmetric(horizontal: 28, vertical: 24),
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: <pw.Widget>[
              // 1. En-tête médical sobre
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                crossAxisAlignment: pw.CrossAxisAlignment.end,
                children: <pw.Widget>[
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: <pw.Widget>[
                      pw.Text(
                        isEnglish
                            ? 'Dusk — Consultation Summary'
                            : 'Dusk — Synthèse de consultation',
                        style: titleStyle,
                      ),
                      pw.SizedBox(height: 2),
                      pw.Text(
                        isEnglish
                            ? 'Migraine, chronic pain & medication log'
                            : 'Suivi des migraines, douleurs chroniques et traitements',
                        style: mutedStyle,
                      ),
                    ],
                  ),
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.end,
                    children: <pw.Widget>[
                      pw.Text(
                        '${isEnglish ? 'Period' : 'Période'} : ${_formatDate(data.periodStart)} – ${_formatDate(data.periodEnd)}',
                        style: sectionStyle,
                      ),
                      pw.Text(
                        isEnglish
                            ? '${data.periodDays} days analyzed'
                            : '${data.periodDays} jours analysés',
                        style: mutedStyle,
                      ),
                    ],
                  ),
                ],
              ),
              pw.Divider(color: PdfColors.black, thickness: 1, height: 14),

              // 2. Bandeau indicateurs clés
              pw.Row(
                children: <pw.Widget>[
                  _kpiBox(
                    label: isEnglish ? 'Crisis days' : 'Jours de crise',
                    value: isEnglish
                        ? '${data.totalCrisisDays} d'
                        : '${data.totalCrisisDays} j',
                    sublabel: isEnglish
                        ? '${data.totalCrisesCount} episode(s)'
                        : '${data.totalCrisesCount} épisode(s)',
                  ),
                  pw.SizedBox(width: 8),
                  _kpiBox(
                    label: isEnglish ? 'Avg. intensity' : 'Intensité moyenne',
                    value: data.averageSeverity == null
                        ? '—'
                        : '${_formatDecimal(data.averageSeverity!, isEnglish: isEnglish)} / 10',
                    sublabel: isEnglish ? 'excluding drafts' : 'hors brouillons',
                  ),
                  pw.SizedBox(width: 8),
                  _kpiBox(
                    label: isEnglish ? 'Avg. duration' : 'Durée moyenne',
                    value: _formatDuration(data.averageDuration),
                    sublabel: isEnglish ? 'ended crises' : 'crises terminées',
                  ),
                  pw.SizedBox(width: 8),
                  _kpiBox(
                    label: isEnglish ? 'Preventive adh.' : 'Observance fond',
                    value: data.overallPreventiveAdherencePercent == null
                        ? '—'
                        : '${data.overallPreventiveAdherencePercent!.round()} %',
                    sublabel: isEnglish
                        ? '${data.preventiveAdherenceSummaries.length} medication(s)'
                        : '${data.preventiveAdherenceSummaries.length} traitement(s)',
                  ),
                ],
              ),
              pw.SizedBox(height: 12),

              // 3. Tableau des traitements de crise (PRN / abus médicamenteux)
              pw.Text(
                isEnglish
                    ? 'Acute medications taken (MOH overuse screening)'
                    : 'Traitements de crise pris (repérage abus médicamenteux)',
                style: sectionStyle,
              ),
              pw.SizedBox(height: 4),
              if (data.acuteUsageSummaries.isEmpty)
                pw.Text(
                  isEnglish
                      ? 'No acute medication recorded during this period.'
                      : 'Aucun traitement de crise enregistré sur la période.',
                  style: mutedStyle,
                )
              else
                pw.TableHelper.fromTextArray(
                  headerStyle: pw.TextStyle(
                    fontSize: 8,
                    fontWeight: pw.FontWeight.bold,
                    color: PdfColors.black,
                  ),
                  cellStyle: bodyStyle,
                  headerDecoration: const pw.BoxDecoration(
                    color: PdfColors.grey200,
                  ),
                  border: pw.TableBorder.all(
                    color: PdfColors.grey400,
                    width: 0.5,
                  ),
                  cellPadding: const pw.EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 3,
                  ),
                  headers: isEnglish
                      ? const <String>[
                          'Medication',
                          'Treatment days',
                          'Intakes',
                          'Total quantity',
                        ]
                      : const <String>[
                          'Molécule',
                          'Jours de prise',
                          'Nb prises',
                          'Quantité totale',
                        ],
                  data: data.acuteUsageSummaries
                      .map(
                        (AcuteMedicationUsageSummary s) => <String>[
                          s.displayName,
                          s.isOveruseRisk
                              ? (isEnglish
                                  ? '${s.distinctTreatmentDays} d (threshold ${s.periodOveruseThreshold} d)'
                                  : '${s.distinctTreatmentDays} j (seuil ${s.periodOveruseThreshold} j)')
                              : (isEnglish
                                  ? '${s.distinctTreatmentDays} d'
                                  : '${s.distinctTreatmentDays} j'),
                          '${s.totalIntakes}',
                          '${_formatUnits(s.totalUnitsTaken, isEnglish: isEnglish)} ${s.unitLabel}(s)',
                        ],
                      )
                      .toList(growable: false),
                ),

              if (data.hasOveruseAlert) ...<pw.Widget>[
                pw.SizedBox(height: 5),
                pw.Container(
                  width: double.infinity,
                  padding: const pw.EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: pw.BoxDecoration(
                    border: pw.Border.all(color: PdfColors.black, width: 0.7),
                    color: PdfColors.grey100,
                    borderRadius: const pw.BorderRadius.all(
                      pw.Radius.circular(3),
                    ),
                  ),
                  child: pw.Text(
                    isEnglish
                        ? 'Overuse indicator (ICHD-3): '
                            '${data.overuseAlerts.map((AcuteMedicationUsageSummary s) => '${s.displayName} (${s.distinctTreatmentDays} d / indicative threshold ${s.periodOveruseThreshold} d)').join('; ')}. '
                            'Discuss during consultation.'
                        : 'Repère de surconsommation (ICHD-3) : '
                            '${data.overuseAlerts.map((AcuteMedicationUsageSummary s) => '${s.displayName} (${s.distinctTreatmentDays} j / seuil indicatif ${s.periodOveruseThreshold} j)').join(' ; ')}. '
                            'À discuter en consultation.',
                    style: pw.TextStyle(
                      fontSize: 7.5,
                      fontWeight: pw.FontWeight.bold,
                      color: PdfColors.black,
                    ),
                  ),
                ),
              ],

              pw.SizedBox(height: 10),

              // 4. Observance détaillée des traitements de fond
              pw.Text(
                isEnglish
                    ? 'Preventive medication adherence'
                    : 'Observance des traitements de fond',
                style: sectionStyle,
              ),
              pw.SizedBox(height: 4),
              if (data.preventiveAdherenceSummaries.isEmpty)
                pw.Text(
                  isEnglish
                      ? 'No active preventive medication during this period.'
                      : 'Aucun traitement de fond actif sur la période.',
                  style: mutedStyle,
                )
              else
                pw.Wrap(
                  spacing: 12,
                  runSpacing: 4,
                  children: data.preventiveAdherenceSummaries
                      .map(
                        (PreventiveAdherenceSummary p) => pw.Text(
                          isEnglish
                              ? '${p.displayName}: ${p.adherencePercent.round()}% (${p.takenDoses}/${p.expectedDoses} doses)'
                              : '${p.displayName} : ${p.adherencePercent.round()} % (${p.takenDoses}/${p.expectedDoses} prises)',
                          style: bodyStyle,
                        ),
                      )
                      .toList(growable: false),
                ),

              pw.SizedBox(height: 10),

              if (data.topTags.isNotEmpty) ...<pw.Widget>[
                pw.Text(
                  '${isEnglish ? 'Frequent triggers / symptoms' : 'Déclencheurs / symptômes fréquents'} : '
                  '${data.topTags.map((({String tag, int count}) t) => '${t.tag} (${t.count})').join(', ')}',
                  style: bodyStyle,
                ),
                pw.SizedBox(height: 8),
              ],

              // 5. Tableau chronologique condensé des crises
              pw.Text(
                isEnglish
                    ? 'Chronological crisis log (newest first)'
                    : 'Journal chronologique des crises (plus récentes en haut)',
                style: sectionStyle,
              ),
              pw.SizedBox(height: 4),
              if (displayedRows.isEmpty)
                pw.Text(
                  isEnglish
                      ? 'No crises recorded during this period.'
                      : 'Aucune crise enregistrée sur la période.',
                  style: mutedStyle,
                )
              else
                pw.TableHelper.fromTextArray(
                  headerStyle: pw.TextStyle(
                    fontSize: 8,
                    fontWeight: pw.FontWeight.bold,
                    color: PdfColors.black,
                  ),
                  cellStyle: const pw.TextStyle(
                    fontSize: 7.8,
                    color: PdfColors.black,
                  ),
                  headerDecoration: const pw.BoxDecoration(
                    color: PdfColors.grey200,
                  ),
                  border: pw.TableBorder.all(
                    color: PdfColors.grey400,
                    width: 0.5,
                  ),
                  cellPadding: const pw.EdgeInsets.symmetric(
                    horizontal: 5,
                    vertical: 2.5,
                  ),
                  columnWidths: const <int, pw.TableColumnWidth>{
                    0: pw.FlexColumnWidth(1.4),
                    1: pw.FlexColumnWidth(0.9),
                    2: pw.FlexColumnWidth(0.9),
                    3: pw.FlexColumnWidth(2.1),
                    4: pw.FlexColumnWidth(2.4),
                  },
                  headers: isEnglish
                      ? const <String>[
                          'Date',
                          'Duration',
                          'Intensity',
                          'Treatment taken',
                          'Note',
                        ]
                      : const <String>[
                          'Date',
                          'Durée',
                          'Intensité',
                          'Traitement pris',
                          'Note',
                        ],
                  data: displayedRows
                      .map(
                        (CrisisReportRow row) => <String>[
                          _formatShortDateTime(row.startedAt),
                          _formatDuration(row.duration),
                          row.severity == null ? '—' : '${row.severity}/10',
                          _truncate(row.treatmentsSummary, maxChars: 34),
                          _truncate(row.note, maxChars: 42),
                        ],
                      )
                      .toList(growable: false),
                ),

              if (hiddenRowsCount > 0) ...<pw.Widget>[
                pw.SizedBox(height: 4),
                pw.Text(
                  isEnglish
                      ? '+ $hiddenRowsCount more crisis(es) during this period (condensed to 1 A4 page).'
                      : '+ $hiddenRowsCount autre(s) crise(s) sur la période (rapport condensé sur 1 page A4).',
                  style: mutedStyle,
                ),
              ],

              pw.Spacer(),
              pw.Divider(color: PdfColors.grey400, thickness: 0.5, height: 10),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: <pw.Widget>[
                  pw.Text(
                    isEnglish
                        ? 'Generated offline by Dusk (100% local data)'
                        : 'Généré hors-ligne par Dusk (données 100 % locales)',
                    style: mutedStyle,
                  ),
                  pw.Text('Page 1 / 1', style: mutedStyle),
                ],
              ),
            ],
          );
        },
      ),
    );

    return doc.save();
  }

  /// Partage ou imprime directement le PDF via la feuille système native.
  Future<void> sharePdf(
    MedicalReportData data, {
    String filename = 'dusk_rapport_medical.pdf',
    bool isEnglish = false,
  }) async {
    final Uint8List bytes = await generate(data, isEnglish: isEnglish);
    await Printing.sharePdf(bytes: bytes, filename: filename);
  }

  static pw.Widget _kpiBox({
    required String label,
    required String value,
    required String sublabel,
  }) {
    return pw.Expanded(
      child: pw.Container(
        padding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        decoration: pw.BoxDecoration(
          border: pw.Border.all(color: PdfColors.grey500, width: 0.6),
          borderRadius: const pw.BorderRadius.all(pw.Radius.circular(4)),
        ),
        child: pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: <pw.Widget>[
            pw.Text(
              label,
              style: const pw.TextStyle(fontSize: 7.5, color: PdfColors.grey700),
            ),
            pw.SizedBox(height: 2),
            pw.Text(
              value,
              style: pw.TextStyle(
                fontSize: 12,
                fontWeight: pw.FontWeight.bold,
                color: PdfColors.black,
              ),
            ),
            pw.Text(
              sublabel,
              style: const pw.TextStyle(fontSize: 7, color: PdfColors.grey600),
            ),
          ],
        ),
      ),
    );
  }
}
