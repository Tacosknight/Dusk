import 'package:drift/native.dart';
import 'package:dusk/app.dart';
import 'package:dusk/core/database/database.dart';
import 'package:dusk/core/database/database_provider.dart';
import 'package:dusk/core/notifications/battery_optimization_service.dart';
import 'package:dusk/core/notifications/notification_diagnostic_state.dart';
import 'package:dusk/core/notifications/notification_providers.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _HealthyNotificationDiagnostic extends NotificationDiagnostic {
  @override
  Future<NotificationDiagnosticState> build() async {
    return const NotificationDiagnosticState(
      notificationsGranted: true,
      exactAlarmsGranted: true,
      batteryOptimizationStatus: BatteryOptimizationStatus.ignored,
    );
  }
}

/// Fait avancer le rendu par petits pas sans jamais bloquer indéfiniment sur
/// un `CircularProgressIndicator` ou un stream SQLite actif.
Future<void> _pumpUntilFound(
  WidgetTester tester,
  Finder finder, {
  int maxPumps = 40,
}) async {
  for (int i = 0; i < maxPumps; i++) {
    await tester.pump(const Duration(milliseconds: 50));
    if (finder.evaluate().isNotEmpty) {
      return;
    }
  }
}

void main() {
  testWidgets(
      'DuskApp — navigation 4 onglets, 1-Tap crise, prise fond et rapport 30j/90j',
      (WidgetTester tester) async {
    // Locale française explicite pour ce parcours smoke test.
    tester.platformDispatcher.localesTestValue = const <Locale>[
      Locale('fr', 'FR'),
    ];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    // Viewport mobile réaliste (évite le clipping du ListView sur 800x600).
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final AppDatabase db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);

    final Medication preventive = await db.medicationsDao.createMedication(
      name: 'Propranolol',
      dosageLabel: '40 mg',
      type: MedicationType.preventive,
      currentStock: 22.0,
      refillThreshold: 5,
      reminderTimes: const <String>['08:00'],
      reminderEnabled: true,
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          notificationDiagnosticProvider
              .overrideWith(_HealthyNotificationDiagnostic.new),
        ],
        child: const DuskApp(),
      ),
    );
    await _pumpUntilFound(tester, find.text('Propranolol 40 mg · 08:00'));

    // 1. Accueil : bouton 1-Tap + traitement de fond visible
    expect(find.text('Déclarer une crise (1-Tap)'), findsOneWidget);
    expect(find.text('Propranolol 40 mg · 08:00'), findsOneWidget);
    expect(find.text('Pris'), findsOneWidget);

    // 2. Valider la prise de fond -> stock décrémenté, 0 crise créée
    await tester.tap(find.text('Pris'));
    await _pumpUntilFound(tester, find.textContaining('validé'));

    final Medication? updatedMed =
        await db.medicationsDao.getMedicationById(preventive.id);
    expect(updatedMed!.currentStock, 21.0);
    expect(await db.crisisEventsDao.getAllCrises(), isEmpty);

    // 3. Déclarer une crise en 1-Tap -> brouillon créé + bandeau avec "Terminer" et "Compléter"
    await tester.tap(find.text('Déclarer une crise (1-Tap)'));
    await _pumpUntilFound(tester, find.text('Compléter'));

    expect(find.text('Terminer'), findsOneWidget);
    expect(find.text('Compléter'), findsOneWidget);
    final List<CrisisEvent> crises = await db.crisisEventsDao.getAllCrises();
    expect(crises, hasLength(1));
    expect(crises.single.isDraft, isTrue);
    expect(crises.single.endedAt, isNull);

    // Clôturer directement la crise depuis l'Accueil -> endedAt renseigné
    await tester.tap(find.text('Terminer'));
    await _pumpUntilFound(tester, find.textContaining('clôturée'));
    final List<CrisisEvent> closedCrises =
        await db.crisisEventsDao.getAllCrises();
    expect(closedCrises.single.endedAt, isNotNull);
    expect(find.text('Terminer'), findsNothing);

    // 4. Naviguer sur les 3 autres onglets sans erreur
    await tester.tap(find.text('Historique'));
    await _pumpUntilFound(tester, find.text('Derniers événements'));
    expect(find.text('Fond pris'), findsOneWidget);
    expect(find.text('Derniers événements'), findsOneWidget);

    await tester.tap(find.text('Traitements'));
    await _pumpUntilFound(tester, find.text('Propranolol 40 mg'));
    expect(find.text('Mes traitements'), findsOneWidget);
    expect(find.text('Propranolol 40 mg'), findsOneWidget);

    await tester.tap(find.text('Rapport'));
    await _pumpUntilFound(tester, find.text('Générer & Partager le PDF'));
    expect(find.text('Rapport médecin'), findsOneWidget);
    expect(find.text('30 jours'), findsOneWidget);
    expect(find.text('90 jours'), findsOneWidget);

    await tester.tap(find.text('90 jours'));
    await _pumpUntilFound(tester, find.text('Générer & Partager le PDF'));
    expect(find.text('Générer & Partager le PDF'), findsOneWidget);

    // Démontage explicite et purge des timers de fermeture Drift (Duration.zero).
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 10));
  });

  testWidgets('DuskApp — English locale renders English UI & tabs',
      (WidgetTester tester) async {
    tester.platformDispatcher.localesTestValue = const <Locale>[
      Locale('en', 'US'),
    ];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final AppDatabase db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          notificationDiagnosticProvider
              .overrideWith(_HealthyNotificationDiagnostic.new),
        ],
        child: const DuskApp(),
      ),
    );
    await _pumpUntilFound(tester, find.text('Log a crisis (1-Tap)'));

    expect(find.text('Log a crisis (1-Tap)'), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('History'), findsOneWidget);
    expect(find.text('Medications'), findsOneWidget);
    expect(find.text('Report'), findsOneWidget);

    await tester.tap(find.text('Report'));
    await _pumpUntilFound(tester, find.text('Generate & Share PDF'));
    expect(find.text('Medical report'), findsOneWidget);
    expect(find.text('Language'), findsOneWidget);

    // Open Settings screen from the gear icon and verify core controls.
    await tester.tap(find.byTooltip('Settings').first);
    await _pumpUntilFound(tester, find.text('Delete all data'));
    expect(find.text('Settings'), findsOneWidget);
    expect(find.text('Export (.json)'), findsOneWidget);
    expect(find.text('Import (.json)'), findsOneWidget);
    expect(find.text('Delete all data'), findsOneWidget);
    expect(find.text('Give feedback on GitHub'), findsOneWidget);
    expect(find.text('github.com/Tacosknight/Dusk'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 10));
  });
}
