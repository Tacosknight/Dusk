import 'package:material_ui/material_ui.dart';

import '../../features/reports/domain/medical_report_models.dart';

/// Chaînes localisées bilingues (Français / English) pour Dusk.
class DuskStrings {
  const DuskStrings._({required this.isEn});

  const DuskStrings.fr() : this._(isEn: false);
  const DuskStrings.en() : this._(isEn: true);

  final bool isEn;
  bool get isFr => !isEn;

  static DuskStrings of(BuildContext context) {
    final Locale? locale = Localizations.maybeLocaleOf(context);
    if (locale != null && locale.languageCode == 'fr') {
      return const DuskStrings.fr();
    }
    return const DuskStrings.en();
  }

  // ---------------------------------------------------------------------------
  // Navigation
  // ---------------------------------------------------------------------------
  String get navHome => isEn ? 'Home' : 'Accueil';
  String get navHistory => isEn ? 'History' : 'Historique';
  String get navMedications => isEn ? 'Medications' : 'Traitements';
  String get navReport => isEn ? 'Report' : 'Rapport';

  // ---------------------------------------------------------------------------
  // Common actions
  // ---------------------------------------------------------------------------
  String get cancel => isEn ? 'Cancel' : 'Annuler';
  String get undo => isEn ? 'Undo' : 'Annuler';
  String get save => isEn ? 'Save' : 'Enregistrer';
  String get saveChanges =>
      isEn ? 'Save changes' : 'Enregistrer les modifications';
  String get add => isEn ? 'Add' : 'Ajouter';
  String get addPlus => isEn ? '+ Add' : '+ Ajouter';
  String get edit => isEn ? 'Edit' : 'Modifier';
  String get delete => isEn ? 'Delete' : 'Supprimer';
  String get archive => isEn ? 'Archive' : 'Archiver';
  String get restore => isEn ? 'Restore' : 'Restaurer';
  String get configure => isEn ? 'Configure' : 'Régler';

  // ---------------------------------------------------------------------------
  // Home
  // ---------------------------------------------------------------------------
  String get ultraDarkTooltip =>
      isEn ? 'Ultra-Dark Crisis Mode' : 'Mode Crise Ultra-Sombre';
  String get batteryBannerText => isEn
      ? 'Battery optimization is active: exempt Dusk for reliable reminders.'
      : 'Optimisation batterie active : exemptez Dusk pour des rappels fiables.';
  String get exactAlarmBannerText => isEn
      ? 'Allow exact reminders to guarantee your preventive schedule.'
      : 'Autorisez les rappels exacts pour garantir vos horaires de fond.';
  String get declareCrisisTitle =>
      isEn ? 'Log a crisis (1-Tap)' : 'Déclarer une crise (1-Tap)';
  String get declareCrisisSubtitle => isEn
      ? 'Timestamp now, add details later'
      : 'Horodater maintenant, détailler plus tard';
  String crisisTimestamped(String hm) =>
      isEn ? 'Crisis timestamped at $hm.' : 'Crise horodatée à $hm.';
  String openCrisisSince(String hm) =>
      isEn ? 'Active crisis since $hm' : 'Crise en cours depuis $hm';
  String openCrisisOn(String dayMonth, String hm) =>
      isEn ? 'Active crisis · $dayMonth $hm' : 'Crise en cours · $dayMonth $hm';
  String get finishCrisis => isEn ? 'Finish' : 'Terminer';
  String get completeCrisis => isEn ? 'Complete' : 'Compléter';
  String crisisClosed(String dur) =>
      isEn ? 'Crisis closed (duration $dur).' : 'Crise clôturée (durée $dur).';
  String get preventiveTodayTitle => isEn
      ? 'Preventive treatment — Today'
      : 'Traitement de fond — Aujourd\'hui';
  String loadMedsError(Object err) => isEn
      ? 'Unable to load medications: $err'
      : 'Impossible de charger les traitements : $err';
  String get noPreventivePlanned => isEn
      ? 'No preventive treatment scheduled.'
      : 'Aucun traitement de fond planifié.';
  String get logStandalonePrn => isEn
      ? '+ Log an acute intake (as needed)'
      : '+ Enregistrer une prise de crise (si besoin)';
  String get prnSheetTitle =>
      isEn ? 'Log an acute intake' : 'Enregistrer une prise de crise';
  String get doseTakenLabel => isEn ? 'Dose taken' : 'Dose prise';
  String get validateIntake => isEn ? 'Confirm intake' : 'Valider la prise';
  String get addAcuteFirst => isEn
      ? 'Add an acute (PRN) medication in the Medications tab.'
      : 'Ajoutez un traitement de crise (PRN) dans l\'onglet Traitements.';
  String intakeCancelled(String name) => isEn
      ? 'Intake undone · $name stock restored.'
      : 'Prise annulée · stock de $name restauré.';
  String intakeValidated(String name, String remaining) => isEn
      ? '$name taken ($remaining left).'
      : '$name validé ($remaining restant(s)).';
  String prnRecorded(String name, String remaining) => isEn
      ? '$name logged ($remaining left).'
      : '$name enregistré ($remaining restant(s)).';
  String takenAt(String hm) => isEn ? 'Taken at $hm' : 'Pris à $hm';
  String get toTake => isEn ? 'To take' : 'À prendre';
  String get takenButton => isEn ? 'Taken' : 'Pris';

  // ---------------------------------------------------------------------------
  // History
  // ---------------------------------------------------------------------------
  String get previousMonth => isEn ? 'Previous month' : 'Mois précédent';
  String get nextMonth => isEn ? 'Next month' : 'Mois suivant';
  String crisisDaysThisMonth(int count) => isEn
      ? '$count crisis day(s) this month'
      : '$count jour(s) de crise ce mois-ci';
  List<String> get weekdayLetters => isEn
      ? const <String>['M', 'T', 'W', 'T', 'F', 'S', 'S']
      : const <String>['L', 'M', 'M', 'J', 'V', 'S', 'D'];
  String calendarError(Object err) =>
      isEn ? 'Calendar error: $err' : 'Erreur calendrier : $err';
  String historyError(Object err) =>
      isEn ? 'History error: $err' : 'Erreur historique : $err';
  String get legendCalm => isEn ? 'Calm' : 'Calme';
  String get legendPreventive => isEn ? 'Preventive' : 'Fond pris';
  String get legendCrisis => isEn ? 'Crisis' : 'Crise';
  String addMissedCrisis(String date) => isEn
      ? '+ Add a missed crisis on $date'
      : '+ Ajouter une crise oubliée le $date';
  String get recentEvents => isEn ? 'Recent events' : 'Derniers événements';
  String get noCrisesThisMonth => isEn
      ? 'No crises recorded this month.'
      : 'Aucune crise enregistrée sur ce mois.';
  String get draftLabel => isEn ? 'Draft' : 'Brouillon';
  String get crisisLabel => isEn ? 'Crisis' : 'Crise';
  String crisisWithSeverity(int sev) =>
      isEn ? 'Crisis ($sev/10)' : 'Crise ($sev/10)';
  String durationPrefix(String dur) =>
      isEn ? 'Duration $dur' : 'Durée $dur';

  // ---------------------------------------------------------------------------
  // Crisis detail
  // ---------------------------------------------------------------------------
  String get crisisDetailTitle =>
      isEn ? 'Crisis details' : 'Détails de la crise';
  String get deleteCrisisTooltip =>
      isEn ? 'Delete crisis' : 'Supprimer la crise';
  String get deleteCrisisDialogTitle =>
      isEn ? 'Delete this crisis?' : 'Supprimer cette crise ?';
  String get deleteCrisisDialogBody => isEn
      ? 'Associated acute medication intakes will be undone and their stock restored.'
      : 'Les prises de traitement de crise associées seront annulées et leur stock restauré.';
  String get crisisDeleted => isEn
      ? 'Crisis deleted · stock restored.'
      : 'Crise supprimée · stock restauré.';
  String deleteError(Object err) => isEn
      ? 'Error deleting crisis: $err'
      : 'Erreur lors de la suppression : $err';
  String saveError(Object err) => isEn
      ? 'Error saving crisis: $err'
      : 'Erreur lors de l\'enregistrement : $err';
  String get crisisUpdated => isEn ? 'Crisis updated.' : 'Crise mise à jour.';
  String get crisisSaved => isEn ? 'Crisis saved.' : 'Crise enregistrée.';
  String get whenDidItStart => isEn
      ? 'When did the crisis start?'
      : 'Quand la crise a-t-elle commencé ?';
  String get presetNow => isEn ? 'Now' : 'Maintenant';
  String get presetLastNight => isEn ? 'Last night' : 'Hier soir';
  String get presetCustom =>
      isEn ? 'Pick date/time' : 'Choisir date/heure';
  String get ongoing => isEn ? 'Ongoing' : 'En cours';
  String summaryDuration(String dur) =>
      isEn ? 'Duration: $dur' : 'Durée : $dur';
  String get painIntensityTitle =>
      isEn ? 'Pain intensity' : 'Intensité de la douleur';
  String get notSpecified => isEn ? 'Not specified' : 'Non renseignée';
  String get scaleMild => isEn ? '1 · Mild' : '1 · Légère';
  String get scaleModerate => isEn ? '5 · Moderate' : '5 · Modérée';
  String get scaleSevere => isEn ? '10 · Intense' : '10 · Intense';
  String get acuteMedsTitle => isEn
      ? 'Acute medication taken (optional)'
      : 'Médicament de crise pris (optionnel)';
  String get noAcuteConfigured => isEn
      ? 'No acute medication configured.'
      : 'Aucun traitement de crise configuré.';
  String acuteSelectedDraft(String label) => isEn
      ? '$label selected (deducted on save).'
      : '$label sélectionné (déduit à l\'enregistrement).';
  String acuteRemoved(String label) =>
      isEn ? '$label removed.' : '$label retiré.';
  String acuteRemovedRestored(String label) => isEn
      ? '$label removed · stock restored.'
      : '$label retiré · stock restauré.';
  String acuteAddedRemaining(String label, String rem) => isEn
      ? '$label added · $rem left.'
      : '$label ajouté · $rem restant(s).';
  String medUpdateError(Object err) => isEn
      ? 'Unable to update medication: $err'
      : 'Impossible de modifier le traitement : $err';
  String get triggersAndSymptomsTitle => isEn
      ? 'Triggers & symptoms (optional)'
      : 'Déclencheurs & symptômes (optionnel)';
  String get noteHint => isEn
      ? 'Add a trigger or symptom note (optional)'
      : 'Ajouter un déclencheur ou symptôme (optionnel)';

  /// Affiche un tag connu traduit en anglais tout en préservant la clé canonique.
  String displayTag(String canonicalTag) {
    if (!isEn) {
      return canonicalTag;
    }
    return const <String, String>{
          'Aura': 'Aura',
          'Photophobie': 'Photophobia',
          'Phonophobie': 'Phonophobia',
          'Nausées': 'Nausea',
          'Stress': 'Stress',
          'Sommeil': 'Sleep',
          'Écrans': 'Screens',
          'Météo': 'Weather',
          'Hydratation': 'Hydration',
          'Cycle': 'Cycle',
        }[canonicalTag] ??
        canonicalTag;
  }

  // ---------------------------------------------------------------------------
  // Medications
  // ---------------------------------------------------------------------------
  String get myMedicationsTitle =>
      isEn ? 'My medications' : 'Mes traitements';
  String get editMedicationTitle =>
      isEn ? 'Edit medication' : 'Modifier le traitement';
  String get addMedicationTitle =>
      isEn ? 'Add medication' : 'Ajouter un traitement';
  String get preventiveType =>
      isEn ? 'Preventive' : 'Traitement de fond';
  String get acuteType => isEn ? 'Acute (PRN)' : 'Traitement de crise';
  String get medNameLabel =>
      isEn ? 'Medication name' : 'Nom du médicament';
  String get dosageOptionalLabel =>
      isEn ? 'Dosage (optional)' : 'Dosage (optionnel)';
  String get currentStockLabel =>
      isEn ? 'Current stock' : 'Stock actuel';
  String get initialStockLabel =>
      isEn ? 'Initial stock' : 'Stock initial';
  String get alertThresholdLabel =>
      isEn ? 'Alert threshold' : 'Seuil alerte';
  String get dosePerIntake => isEn ? 'Dose per intake:' : 'Dose par prise :';
  String get dailyReminderTimes => isEn
      ? 'Daily reminder times'
      : 'Horaires de rappel quotidiens';
  String get addReminderTime =>
      isEn ? 'Add a time' : 'Ajouter un horaire';
  String get enableAntiDozeReminders => isEn
      ? 'Enable daily anti-Doze reminders'
      : 'Activer les rappels quotidiens anti-Doze';
  String medUpdated(String name) =>
      isEn ? '$name updated.' : '$name mis à jour.';
  String medAdded(String name) => isEn ? '$name added.' : '$name ajouté.';
  String archiveMedQuestion(String name) =>
      isEn ? 'Archive $name?' : 'Archiver $name ?';
  String get archiveMedBody => isEn
      ? 'This medication will no longer appear in your list and its reminders will be disabled. Your history and reports remain intact.'
      : 'Ce traitement ne sera plus affiché dans votre liste et ses rappels seront désactivés. Votre historique et vos rapports restent intacts.';
  String medArchived(String name) => isEn
      ? '$name archived (history preserved).'
      : '$name archivé (historique conservé).';
  String get archiveThisMed =>
      isEn ? 'Archive this medication' : 'Archiver ce traitement';
  String refillTitle(String name) =>
      isEn ? 'Refill $name' : 'Recharger $name';
  String get quantityAddedLabel =>
      isEn ? 'Quantity added' : 'Quantité ajoutée';
  String stockRefilled(String name, String remaining) => isEn
      ? '$name stock refilled ($remaining left).'
      : 'Stock de $name rechargé ($remaining restant(s)).';
  String get preventiveSectionTitle => isEn
      ? 'Preventive treatment (daily)'
      : 'Traitement de fond (quotidien)';
  String get acuteSectionTitle => isEn
      ? 'Acute treatments (as needed / PRN)'
      : 'Traitements de crise (si besoin / PRN)';
  String get noPreventiveSaved => isEn
      ? 'No preventive medication saved.'
      : 'Aucun traitement de fond enregistré.';
  String get noAcuteSaved => isEn
      ? 'No acute (PRN) medication saved.'
      : 'Aucun traitement de crise (PRN) enregistré.';
  String get preventiveSeparationHint => isEn
      ? 'Preventive intakes never create a crisis entry in your journal.'
      : 'Les prises de fond ne créent jamais d\'épisode de crise dans votre journal.';
  String get dailyIntakeLabel => isEn ? 'Daily intake' : 'Prise quotidienne';
  String everyDayAt(String times) =>
      isEn ? 'Every day at $times' : 'Tous les jours à $times';
  String get asNeededCrisis => isEn ? 'As needed (crisis)' : 'Si besoin (crise)';
  String lowStockLabel(String count, String unit) => isEn
      ? 'Only $count $unit(s) left — Refill'
      : 'Plus que $count $unit(s) — Renouveler';
  String stockRemainingLabel(String count, String unit) => isEn
      ? '$count $unit(s) remaining'
      : '$count $unit(s) restant(s)';
  String get criticalReminderActive =>
      isEn ? 'Critical reminder active' : 'Rappel critique actif';
  String editTooltip(String name) => isEn ? 'Edit $name' : 'Modifier $name';
  String get refillStockButton =>
      isEn ? 'Refill stock' : 'Recharger le stock';
  String genericError(Object err) => isEn ? 'Error: $err' : 'Erreur : $err';

  // ---------------------------------------------------------------------------
  // Reports & settings
  // ---------------------------------------------------------------------------
  String get reportScreenTitle =>
      isEn ? 'Medical report' : 'Rapport médecin';
  String get pdfCardTitle => isEn
      ? 'Consultation summary (1-page PDF)'
      : 'Synthèse de consultation (PDF 1 page)';
  String reportPeriodLabel(ReportPeriod period) => switch (period) {
        ReportPeriod.days30 => isEn ? '30 days' : '30 jours',
        ReportPeriod.days90 => isEn ? '90 days' : '90 jours',
      };
  String get pdfReadyMessage => isEn
      ? 'PDF summary ready to share.'
      : 'Synthèse PDF prête pour le partage.';
  String pdfExportError(Object err) =>
      isEn ? 'PDF export error: $err' : 'Erreur export PDF : $err';
  String reportCalcError(Object err) =>
      isEn ? 'Report calculation error: $err' : 'Erreur calcul rapport : $err';
  String get previewCardTitle =>
      isEn ? 'Medical sheet preview' : 'Aperçu fiche médicale';
  String get metricCrisisDays => isEn ? 'Crisis days' : 'Jours crise';
  String get metricAvgSeverity => isEn ? 'Avg. intensity' : 'Intensité moy.';
  String get metricAcuteIntakes => isEn ? 'Acute meds' : 'Trait. crise';
  String daysShort(int n) => isEn ? '$n d' : '$n j';
  String intakesCount(int n) => isEn ? '$n intakes' : '$n prises';
  String overuseBannerText(String items) => isEn
      ? 'Overuse indicator: $items. Discuss with your doctor.'
      : 'Repère de surconsommation : $items. À évoquer avec votre médecin.';
  String overuseItemSummary(String name, int days, int threshold) => isEn
      ? '$name ($days d / threshold $threshold d)'
      : '$name ($days j / seuil $threshold j)';
  String frequentTagsLine(String list) =>
      isEn ? 'Frequent tags: $list' : 'Tags fréquents : $list';
  String get generateSharePdf =>
      isEn ? 'Generate & Share PDF' : 'Générer & Partager le PDF';
  String get persistentNotifTitle =>
      isEn ? 'Persistent 1-Tap notification' : 'Notification permanente 1-Tap';
  String get persistentNotifSubtitle => isEn
      ? 'Keeps a discreet "Log a crisis" button in your notification shade.'
      : 'Garde un bouton « Déclarer une crise » discret dans la barre de notifications.';
  String get shortcutEnabled =>
      isEn ? 'Persistent shortcut enabled.' : 'Raccourci permanent activé.';
  String get shortcutHidden =>
      isEn ? 'Persistent shortcut hidden.' : 'Raccourci permanent masqué.';
  String get languageTitle => isEn ? 'Language' : 'Langue';
  String get languageSystem => isEn ? 'System' : 'Système';
  String get languageFrench => 'Français';
  String get languageEnglish => 'English';
  String get localPrivacyTitle =>
      isEn ? '100% local privacy' : 'Confidentialité 100 % locale';
  String get localPrivacyBadge => isEn
      ? 'No account · No ads · Data stored only on this device'
      : 'Aucun compte · Aucune pub · Données uniquement sur cet appareil';
  String get backupButton => isEn ? 'Backup (.json)' : 'Sauvegarder (.json)';
  String get backupSaved => isEn
      ? 'JSON backup saved to your device.'
      : 'Sauvegarde JSON enregistrée dans votre appareil.';
  String get backupCancelled =>
      isEn ? 'Backup cancelled.' : 'Sauvegarde annulée.';
  String get backupCopied => isEn
      ? 'JSON backup copied to clipboard.'
      : 'Sauvegarde JSON copiée dans le presse-papiers.';
  String restoreSuccess(int meds, int crises) => isEn
      ? 'Restore complete: $meds medications, $crises crises.'
      : 'Restauration réussie : $meds traitements, $crises crises.';
  String get restoreCancelled =>
      isEn ? 'Restore cancelled.' : 'Restauration annulée.';
  String get confirmRestoreTitle =>
      isEn ? 'Confirm restore?' : 'Confirmer la restauration ?';
  String get confirmRestoreBody => isEn
      ? 'This action will permanently replace all current data on this device with this backup:'
      : 'Cette action remplacera définitivement toutes les données actuelles de l\'appareil par cette sauvegarde :';
  String exportedOn(String date, String hm) =>
      isEn ? 'Exported on $date at $hm' : 'Exportée le $date à $hm';
  String backupPreviewCounts(int meds, int logs, int crises) => isEn
      ? '• $meds medication(s)\n• $logs logged intake(s)\n• $crises crisis event(s)'
      : '• $meds traitement(s)\n• $logs prise(s) enregistrée(s)\n• $crises crise(s)';
  String get replaceAndRestore =>
      isEn ? 'Replace & restore' : 'Remplacer et restaurer';
  String get manualRestoreTitle =>
      isEn ? 'Restore a JSON backup' : 'Restaurer une sauvegarde JSON';
  String get manualRestoreHint => isEn
      ? 'Paste the contents of a Dusk backup (schemaVersion: 1). Validation runs before any overwrite.'
      : 'Collez le contenu d\'une sauvegarde Dusk (schemaVersion: 1). La validation est exécutée avant tout écrasement.';
  String get footerTagline => isEn
      ? 'Dusk — Free, ad-free and independent'
      : 'Dusk — Gratuit, sans pub et indépendant';

  // ---------------------------------------------------------------------------
  // Settings
  // ---------------------------------------------------------------------------
  String get settingsTitle => isEn ? 'Settings' : 'Paramètres';
  String get settingsTooltip => isEn ? 'Settings' : 'Paramètres';
  String get preferencesSection => isEn ? 'Preferences' : 'Préférences';
  String get localDataSection => isEn ? 'Local data' : 'Données locales';
  String get exportDataButton => isEn ? 'Export (.json)' : 'Exporter (.json)';
  String get importDataButton => isEn ? 'Import (.json)' : 'Importer (.json)';
  String get deleteAllDataButton =>
      isEn ? 'Delete all data' : 'Supprimer toutes les données';
  String get deleteAllDialogTitle =>
      isEn ? 'Delete all local data?' : 'Supprimer toutes les données ?';
  String get deleteAllDialogBody => isEn
      ? 'All medications, intake history, and crises stored on this device will be permanently erased, and reminders will be cancelled. Export a backup first if needed.'
      : 'Tous les traitements, historiques de prises et crises enregistrés sur cet appareil seront définitivement effacés, et les rappels seront annulés. Pensez à exporter une sauvegarde avant si besoin.';
  String get deleteAllConfirmAction =>
      isEn ? 'Erase everything' : 'Tout supprimer';
  String get allDataDeleted => isEn
      ? 'All local data has been erased.'
      : 'Toutes les données locales ont été supprimées.';
  String get feedbackSection => isEn ? 'Feedback & About' : 'Avis & À propos';
  String get giveFeedbackTitle =>
      isEn ? 'Give feedback on GitHub' : 'Donner un avis sur GitHub';
  String get giveFeedbackSubtitle => isEn
      ? 'Suggest an improvement, report a bug, or view the source code'
      : 'Proposer une amélioration, signaler un bug ou voir le code source';
  String get linkCopiedFallback => isEn
      ? 'GitHub link copied to clipboard.'
      : 'Lien GitHub copié dans le presse-papiers.';
}
