import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'l10n/app_localizations.dart';
import 'screens/home_screen.dart';
import 'services/anger_click_controller.dart';
import 'services/coach_service.dart';
import 'services/export_service.dart';
import 'services/local_database_repository.dart';
import 'services/telemetry_sync_service.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final repository = await LocalDatabaseRepository.open();
  final telemetrySync = TelemetrySyncService(repository: repository);
  final exportService = ExportService(repository: repository);
  final controller = AngerClickController(
    repository: repository,
    telemetrySync: telemetrySync,
    coachService: const LocalPatternCoachService(),
    exportService: exportService,
  );
  await controller.initialize();
  runApp(AngerClickApp(controller: controller));
}

class AngerClickApp extends StatelessWidget {
  const AngerClickApp({super.key, required this.controller});

  final AngerClickController controller;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        return MaterialApp(
          onGenerateTitle: (ctx) => AppLocalizations.of(ctx)!.appTitle,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: controller.prefs.themeMode,
          locale: controller.effectiveLocale,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: HomeScreen(controller: controller),
        );
      },
    );
  }
}
