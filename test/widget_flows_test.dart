import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:anger_click/main.dart';
import 'package:anger_click/screens/full_history_screen.dart';
import 'package:anger_click/screens/home_screen.dart';
import 'package:anger_click/services/anger_click_controller.dart';
import 'package:anger_click/services/coach_service.dart';
import 'package:anger_click/services/export_service.dart';
import 'package:anger_click/services/local_database_repository.dart';
import 'package:anger_click/services/telemetry_sync_service.dart';
import 'package:anger_click/widgets/intensity_ten_modal.dart';
import 'package:anger_click/widgets/onboarding_modal.dart';
import 'package:anger_click/widgets/telemetry_consent_dialog.dart';
import 'package:anger_click/widgets/warning_modal.dart';
import 'package:anger_click/widgets/zen_modal.dart';

void main() {
  sqfliteFfiInit();

  const testTimeout = Timeout(Duration(seconds: 15));

  Future<void> pumpUi(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
  }

  Future<void> tapVisible(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await pumpUi(tester);
    await tester.tap(finder);
    await pumpUi(tester);
  }

  Future<AngerClickController> buildTestController({
    Map<String, Object> legacyPrefs = const {},
    bool markOnboarded = false,
    bool markTelemetryPrompted = false,
  }) async {
    SharedPreferences.setMockInitialValues(legacyPrefs);
    final prefs = await SharedPreferences.getInstance();
    final db = await databaseFactoryFfiNoIsolate.openDatabase(
      inMemoryDatabasePath,
      options: OpenDatabaseOptions(
        version: 1,
        singleInstance: false,
        onCreate: LocalDatabaseRepository.onCreateSchema,
      ),
    );
    final repo = LocalDatabaseRepository.withDatabase(
      db,
      nowProvider: () => DateTime(2026, 11, 29, 15, 0),
    );
    final telemetry = TelemetrySyncService(
      repository: repo,
      httpClient: MockClient((_) async => http.Response('1', 200)),
      supabaseUrl: '',
      supabaseAnonKey: '',
      appPlatform: 'ios',
      appVersion: '2.0.0',
    );
    final exporter = ExportService(
      repository: repo,
      shareFileCallback: ({
        required String fileName,
        required String content,
        required String mimeType,
      }) async =>
          true,
      pickBackupFileCallback: () async => null,
    );
    final controller = AngerClickController(
      repository: repo,
      telemetrySync: telemetry,
      coachService: const LocalPatternCoachService(),
      exportService: exporter,
      legacyPrefsProvider: () async => prefs,
    );
    await controller.initialize();
    if (markOnboarded) {
      await controller.completeOnboarding(telemetryOptIn: false);
    }
    if (markTelemetryPrompted) {
      await controller.acknowledgeTelemetryPrompt(optIn: false);
    }
    return controller;
  }

  testWidgets('1. Onboarding 4-step flow with telemetry opt-in completes cleanly',
      timeout: testTimeout, (tester) async {
    final controller = await buildTestController();

    await tester.pumpWidget(AngerClickApp(controller: controller));
    await pumpUi(tester);

    expect(find.byType(OnboardingModal), findsOneWidget);

    await tester.tap(find.text('Next'));
    await pumpUi(tester);
    await tester.tap(find.text('Next'));
    await pumpUi(tester);
    await tester.tap(find.text('Next'));
    await pumpUi(tester);

    await tapVisible(tester, find.byType(SwitchListTile));
    await tester.tap(find.text('Get Started'));
    await pumpUi(tester);

    expect(find.byType(OnboardingModal), findsNothing);
    expect(controller.prefs.onboardingComplete, isTrue);
    expect(controller.prefs.telemetryOptIn, isTrue);

    await controller.disposeResources();
  });

  testWidgets('2. Upgraded legacy user sees TelemetryConsentDialog once and never again',
      timeout: testTimeout, (tester) async {
    final controller = await buildTestController(
      legacyPrefs: {
        'rageData': jsonEncode({
          'onboardingComplete': true,
          'goals': {'daily': 3},
          'history': [],
          'gratitude': [],
        }),
      },
    );

    await tester.pumpWidget(AngerClickApp(controller: controller));
    await pumpUi(tester);

    expect(find.byType(TelemetryConsentDialog), findsOneWidget);
    await tester.tap(find.text('Yes, Share Anonymously'));
    await pumpUi(tester);

    expect(find.byType(TelemetryConsentDialog), findsNothing);
    expect(controller.prefs.telemetryOptIn, isTrue);
    expect(controller.prefs.telemetryPrompted, isTrue);

    // Re-pump HomeScreen with fresh widget tree: dialog must never reappear
    await tester.pumpWidget(const SizedBox.shrink());
    await pumpUi(tester);
    await tester.pumpWidget(AngerClickApp(controller: controller));
    await pumpUi(tester);
    expect(find.byType(TelemetryConsentDialog), findsNothing);

    await controller.disposeResources();
  });

  testWidgets('3. Logging intensity 10 shows IntensityTenModal once and keeps HomeScreen mounted (no double pop)',
      timeout: testTimeout, (tester) async {
    final controller = await buildTestController(
      markOnboarded: true,
      markTelemetryPrompted: true,
    );

    await tester.pumpWidget(AngerClickApp(controller: controller));
    await pumpUi(tester);

    await tapVisible(tester, find.byIcon(Icons.bolt));

    final slider = find.byType(Slider);
    await tester.drag(slider, const Offset(400, 0));
    await pumpUi(tester);

    await tapVisible(tester, find.text('Save'));

    expect(find.byType(IntensityTenModal), findsOneWidget);
    await tester.tap(find.text('Got it'));
    await pumpUi(tester);

    expect(find.byType(IntensityTenModal), findsNothing);
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(controller.stats.todayCount, 1);

    await controller.disposeResources();
  });

  testWidgets('4. Protective Cooldown opens WarningModal at goal+4 and allows Zen or Log Anyway',
      timeout: testTimeout, (tester) async {
    final controller = await buildTestController(
      markOnboarded: true,
      markTelemetryPrompted: true,
    );

    for (var i = 0; i < 7; i++) {
      await controller.addEpisode(intensity: 5, tags: const ['work']);
    }

    await tester.pumpWidget(AngerClickApp(controller: controller));
    await pumpUi(tester);

    await tapVisible(tester, find.byIcon(Icons.bolt));

    expect(find.byType(WarningModal), findsOneWidget);
    await tester.tap(find.text('Log Episode Anyway'));
    await pumpUi(tester);

    expect(find.byType(WarningModal), findsNothing);
    expect(find.text('Record Episode'), findsOneWidget);

    await controller.disposeResources();
  });

  testWidgets('5. ZenModal switches pattern, runs 2s, and closes with zero pending timers',
      timeout: testTimeout, (tester) async {
    final controller = await buildTestController(
      markOnboarded: true,
      markTelemetryPrompted: true,
    );

    await tester.pumpWidget(AngerClickApp(controller: controller));
    await pumpUi(tester);

    await tapVisible(tester, find.text('Zen Mode'));
    expect(find.byType(ZenModal), findsOneWidget);

    await tester.tap(find.text('4-7-8 Deep'));
    await tester.pump(const Duration(seconds: 2));

    await tester.tap(find.text('Close'));
    await pumpUi(tester);
    expect(find.byType(ZenModal), findsNothing);

    await controller.disposeResources();
  });

  testWidgets('6. Gratitude save, edit, and Reset All Data clears UI immediately without double pop',
      timeout: testTimeout, (tester) async {
    final controller = await buildTestController(
      markOnboarded: true,
      markTelemetryPrompted: true,
    );

    await tester.pumpWidget(AngerClickApp(controller: controller));
    await pumpUi(tester);

    final gratitudeField = find.widgetWithText(TextField, 'Write something positive...');
    await tester.ensureVisible(gratitudeField);
    await pumpUi(tester);
    await tester.enterText(gratitudeField, 'Peaceful morning');
    await pumpUi(tester);

    await tapVisible(tester, find.text("Save Today's Entry"));
    expect(controller.todayGratitude?.text, 'Peaceful morning');
    expect(find.text("Update Today's Entry"), findsOneWidget);

    await tapVisible(tester, find.byTooltip('Reset All Data?'));
    await tester.tap(find.text('Yes, Reset'));
    await pumpUi(tester);

    expect(find.byType(HomeScreen), findsOneWidget);
    expect(controller.todayGratitude, isNull);
    expect(find.text("Save Today's Entry"), findsOneWidget);

    await controller.disposeResources();
  });

  testWidgets('7. SettingsScreen switches language to Spanish and ThemeMode to Dark live',
      timeout: testTimeout, (tester) async {
    final controller = await buildTestController(
      markOnboarded: true,
      markTelemetryPrompted: true,
    );

    await tester.pumpWidget(AngerClickApp(controller: controller));
    await pumpUi(tester);

    await tapVisible(tester, find.byTooltip('Settings'));

    await tapVisible(tester, find.text('Español'));
    await tapVisible(tester, find.text('Oscuro'));

    expect(controller.prefs.localeOverride, 'es');
    expect(controller.prefs.themeMode, ThemeMode.dark);
    expect(find.text('Ajustes'), findsOneWidget);

    await controller.disposeResources();
  });

  testWidgets('8. FullHistoryScreen supports filtering, editing, and deleting an episode',
      timeout: testTimeout, (tester) async {
    final controller = await buildTestController(
      markOnboarded: true,
      markTelemetryPrompted: true,
    );

    await controller.addEpisode(intensity: 4, notes: 'Mild traffic', tags: const ['traffic']);
    await controller.addEpisode(intensity: 9, notes: 'Urgent deadline', tags: const ['work']);

    await tester.pumpWidget(AngerClickApp(controller: controller));
    await pumpUi(tester);

    await tapVisible(tester, find.byTooltip('Full History'));

    final historyScope = find.byType(FullHistoryScreen);
    expect(find.descendant(of: historyScope, matching: find.text('Mild traffic')), findsOneWidget);
    expect(find.descendant(of: historyScope, matching: find.text('Urgent deadline')), findsOneWidget);

    await tester.tap(find.descendant(
      of: historyScope,
      matching: find.widgetWithText(ChoiceChip, 'Work'),
    ));
    await pumpUi(tester);
    expect(find.descendant(of: historyScope, matching: find.text('Urgent deadline')), findsOneWidget);
    expect(find.descendant(of: historyScope, matching: find.text('Mild traffic')), findsNothing);

    // Edit the filtered episode
    await tester.tap(find.descendant(of: historyScope, matching: find.byIcon(Icons.edit_outlined)));
    await pumpUi(tester);
    final noteField = find.widgetWithText(TextField, 'Urgent deadline');
    await tester.enterText(noteField, 'Updated deadline');
    await tapVisible(tester, find.text('Save'));
    expect(find.descendant(of: historyScope, matching: find.text('Updated deadline')), findsOneWidget);

    // Delete the filtered episode
    await tester.tap(find.descendant(of: historyScope, matching: find.byIcon(Icons.delete_outline)));
    await pumpUi(tester);
    await tester.tap(find.text('Delete'));
    await pumpUi(tester);

    expect(find.descendant(of: historyScope, matching: find.text('Updated deadline')), findsNothing);
    expect(controller.allEpisodes, hasLength(1));

    await controller.disposeResources();
  });
}
