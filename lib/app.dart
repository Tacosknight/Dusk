import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'core/database/database.dart';
import 'core/l10n/dusk_strings.dart';
import 'core/notifications/notification_providers.dart';
import 'core/notifications/quick_crisis_launcher.dart';
import 'core/settings/app_settings_service.dart';
import 'core/theme/dusk_theme.dart';
import 'core/theme/ultra_dark_mode_provider.dart';
import 'core/utils/dusk_feedback.dart';
import 'core/utils/french_date_format.dart';
import 'features/crises/application/crises_providers.dart';
import 'features/crises/presentation/history_screen.dart';
import 'features/home/presentation/home_screen.dart';
import 'features/medications/application/medications_providers.dart';
import 'features/medications/presentation/medications_screen.dart';
import 'features/reports/application/reports_providers.dart';
import 'features/reports/presentation/reports_screen.dart';

class DuskApp extends ConsumerWidget {
  const DuskApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLanguage appLanguage =
        ref.watch(appLanguageSettingProvider).value ?? AppLanguage.system;
    final Locale? resolvedLocale = switch (appLanguage) {
      AppLanguage.system => null,
      AppLanguage.fr => const Locale('fr', 'FR'),
      AppLanguage.en => const Locale('en', 'US'),
    };

    return MaterialApp(
      title: 'Dusk',
      debugShowCheckedModeBanner: false,
      locale: resolvedLocale,
      supportedLocales: const <Locale>[
        Locale('en'),
        Locale('en', 'US'),
        Locale('fr'),
        Locale('fr', 'FR'),
      ],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      theme: DuskTheme.dark(),
      darkTheme: DuskTheme.dark(),
      themeMode: ThemeMode.dark,
      home: const DuskShellScreen(),
    );
  }
}

class DuskShellScreen extends ConsumerStatefulWidget {
  const DuskShellScreen({super.key});

  @override
  ConsumerState<DuskShellScreen> createState() => _DuskShellScreenState();
}

class _DuskShellScreenState extends ConsumerState<DuskShellScreen>
    with WidgetsBindingObserver {
  int _selectedIndex = 0;
  final QuickCrisisLauncher _quickCrisisLauncher = QuickCrisisLauncher();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _attachQuickCrisisLauncher();
    });
  }

  Future<void> _attachQuickCrisisLauncher() async {
    final bool pending = await _quickCrisisLauncher.attachAndConsumePending(
      onTrigger: _handleExternalQuickCrisis,
    );
    if (pending && mounted) {
      await _handleExternalQuickCrisis();
    }
  }

  Future<void> _handleExternalQuickCrisis() async {
    DuskFeedback.medium();
    final CrisisEvent draft =
        await ref.read(crisesControllerProvider.notifier).declareOneTap();
    if (!mounted) {
      return;
    }
    setState(() => _selectedIndex = 0);
    final DuskStrings s = DuskStrings.of(context);
    DuskFeedback.showSnackBar(
      context,
      s.crisisTimestamped(FrenchDateFormat.timeHm(draft.startedAt)),
      isWarmAccent: true,
    );
  }

  @override
  void dispose() {
    _quickCrisisLauncher.detach();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  /// Rafraîchit les vues dérivées au retour dans l'app (ex: crise 1-Tap depuis
  /// la notification permanente ou changement des réglages batterie Android).
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      ref.invalidate(monthlyCalendarSummaryProvider);
      ref.invalidate(medicalReportDataProvider);
      ref.invalidate(dailyPreventiveChecklistProvider);
      ref.invalidate(notificationDiagnosticProvider);
    }
  }

  void _selectTab(int index) {
    setState(() => _selectedIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    final bool ultraDark = ref.watch(ultraDarkModeProvider);
    final DuskStrings s = DuskStrings.of(context);

    final List<Widget> screens = <Widget>[
      HomeScreen(onOpenMedicationsTab: () => _selectTab(2)),
      const HistoryScreen(),
      const MedicationsScreen(),
      const ReportsScreen(),
    ];

    return Scaffold(
      backgroundColor: DuskColors.background,
      body: SafeArea(
        bottom: false,
        child: IndexedStack(
          index: _selectedIndex,
          children: screens,
        ),
      ),
      bottomNavigationBar: AnimatedOpacity(
        duration: const Duration(milliseconds: 120),
        opacity: ultraDark && _selectedIndex == 0 ? 0.65 : 1.0,
        child: Container(
          decoration: const BoxDecoration(
            color: DuskColors.surfaceContainer,
            border: Border(
              top: BorderSide(color: DuskColors.outlineVariant, width: 1),
            ),
          ),
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
              child: Row(
                children: <Widget>[
                  _NavTabItem(
                    icon: Icons.home_outlined,
                    label: s.navHome,
                    selected: _selectedIndex == 0,
                    onTap: () => _selectTab(0),
                  ),
                  _NavTabItem(
                    icon: Icons.history_outlined,
                    label: s.navHistory,
                    selected: _selectedIndex == 1,
                    onTap: () => _selectTab(1),
                  ),
                  _NavTabItem(
                    icon: Icons.medication_outlined,
                    label: s.navMedications,
                    selected: _selectedIndex == 2,
                    onTap: () => _selectTab(2),
                  ),
                  _NavTabItem(
                    icon: Icons.description_outlined,
                    label: s.navReport,
                    selected: _selectedIndex == 3,
                    onTap: () => _selectTab(3),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavTabItem extends StatelessWidget {
  const _NavTabItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Color foreground =
        selected ? DuskColors.onSurface : DuskColors.onSurfaceVariant;

    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 56),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                decoration: BoxDecoration(
                  color: selected
                      ? DuskColors.surfaceContainerHigh
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(9999),
                ),
                child: Icon(icon, size: 22, color: foreground),
              ),
              const SizedBox(height: 4),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w400,
                  color: foreground,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
