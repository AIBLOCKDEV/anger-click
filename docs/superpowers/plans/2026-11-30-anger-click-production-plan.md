# Anger Click Production Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Transform Anger Click into a crash-free, bilingual (ES/EN), offline-first Flutter application for Android and iOS (iPhone) backed by local SQLite and write-only anonymous Supabase (PostgreSQL) telemetry ready for analytics and future AI training at $0/month server cost.

**Architecture:** Local SQLite (`sqflite`) is the single source of truth for episodes, gratitude entries, Zen sessions, closed-day evaluations, settings, and an offline `telemetry_outbox` queue. A reactive `ChangeNotifier` (`AngerClickController`) drives Material 3 Light/Dark localized UI and delegates $0 on-device coaching to `LocalPatternCoachService` behind `CoachService`. Opted-in, strictly PII-free events sync in batches of up to 50 via PostgREST RPC (`ingest_anonymous_events` / `delete_cohort_events`) guarded by PostgreSQL RLS and `SECURITY DEFINER`.

**Tech Stack:** Flutter 3.47+ / Dart 3.13+, `sqflite`, `sqflite_common_ffi`, `path_provider`, `share_plus`, `file_selector`, `http`, `fl_chart`, `intl`, `flutter_localizations`, `shared_preferences` (legacy migration only), PostgreSQL (Supabase).

**Spec:** `docs/superpowers/specs/2026-11-30-anger-click-production-design.md`

## Global Constraints

- Flutter SDK `>=3.0.0 <4.0.0`; unified `com.angerclick.app` ID on Android and iOS (iOS minimum `13.0`); `NSPrivacyTracking = false` in `ios/Runner/PrivacyInfo.xcprivacy`.
- Server/AI runtime cost: `$0/month` (`LocalPatternCoachService` + Supabase Free Tier).
- Strict anti-PII: never upload `notes`, `gratitude`, names, emails, or custom trigger text (map all user-created triggers to `'custom'`); never enqueue/send telemetry unless `telemetry_opt_in == true`.
- Supabase credentials injected only via `--dart-define=SUPABASE_URL=...` and `--dart-define=SUPABASE_ANON_KEY=...` (safe no-op when empty).
- Quality gates: `flutter analyze --fatal-infos` (0 issues), 100% `flutter test` passing with real `sqflite_common_ffi` in-memory DBs and `MockClient`.

## Review Focus

- **Midnight / Week / Year Rollovers & Closed-Day Gaps:** App remains closed for multiple days across a Sunday->Monday ISO week boundary or Dec 31->Jan 1; opening the app must evaluate every missed closed day sequentially (`+15 XP` for 0-episode days, `+10 XP` for `1..daily_goal`, streak reset on `> daily_goal`) and keep weekly/monthly/yearly charts scoped strictly to the current period.
- **Historical Episode Edits & `daily_goal` Changes:** Changing `daily_goal` in Settings must never retroactively strip XP/streaks from closed rows in `daily_evaluations`; editing/deleting an episode on an already-closed date must adjust only that date's row against its locked `goal_used` and recompute streaks deterministically.
- **Corrupt / Partial Legacy `SharedPreferences` & Backup JSON:** Invalid JSON, missing fields, or out-of-range intensities during legacy migration or JSON restore must never crash or corrupt existing SQLite rows; JSON restore must replace tables atomically without re-enqueuing restored events to `telemetry_outbox`.
- **Modal Lifecycle & Rapid Dismiss:** Closing `ZenModal`, `NoteModal`, `IntensityTenModal`, or `ResetModal` immediately or mid-animation must never trigger double `Navigator.pop`, leaked `Timer`s, or `BuildContext` usage after unmount.
- **Offline Batch Ordering & Opt-Out Privacy:** Events logged offline hours/days apart must retain strict relative order (`client_seq`) and elapsed minutes (`minutes_since_prev_event`) without uploading timestamps; disabling opt-in or deleting cloud data must purge local pending outbox items and enqueue/execute `delete_cohort_events(p_cohort_id)`.

---

### Task 1: Repository Hygiene, Dependencies, Localization Scaffolding (`l10n`), and Native Platforms

**Files:**
- Modify: `.gitignore`, `pubspec.yaml`, `analysis_options.yaml`, `android/app/build.gradle`, `macos/Runner/Configs/AppInfo.xcconfig`, `macos/Runner/DebugProfile.entitlements`, `macos/Runner/Release.entitlements`
- Remove from Git: `android/.gradle/`, `android/local.properties` (cached only), `SETUP_ANDROID_SDK.md`, `SOLUCION_SDK.md`, `setup_android_sdk.ps1`
- Create: `l10n.yaml`, `lib/l10n/app_en.arb`, `lib/l10n/app_es.arb`, `ios/` (`flutter create --platforms=ios`), `ios/Runner/PrivacyInfo.xcprivacy`

**Interfaces:**
- Produces: `package:anger_click/l10n/app_localizations.dart` (`AppLocalizations`) with full ES/EN keys; clean `ios/` + `android/` + `macos/` native configs.

- [ ] **Step 1:** Update `.gitignore`, untrack `android/.gradle`, `android/local.properties`, and remove Windows SDK setup scripts/docs.
- [ ] **Step 2:** Update `pubspec.yaml` (`version: 2.0.0+2`, runtime deps `flutter_localizations`, `sqflite`, `path`, `path_provider`, `share_plus`, `file_selector`, `fl_chart`, `intl`, `http`, `shared_preferences`, `cupertino_icons`; dev deps `sqflite_common_ffi`, `flutter_lints`) and `analysis_options.yaml` excludes.
- [ ] **Step 3:** Create `l10n.yaml`, `lib/l10n/app_en.arb`, and `lib/l10n/app_es.arb`; run `flutter pub get && flutter gen-l10n` -> Expected: exit 0, `app_localizations.dart` generated.
- [ ] **Step 4:** Generate `ios/` via `flutter create --platforms=ios --org com.angerclick --project-name anger_click .`, set `com.angerclick.app` & iOS `13.0`, configure `Info.plist` (`Anger Click`, `en`/`es`, `ITSAppUsesNonExemptEncryption=false`), add & register `ios/Runner/PrivacyInfo.xcprivacy`, and update `android/app/build.gradle` + `macos/` configs.
- [ ] **Step 5:** Verify `plutil -lint ios/Runner/Info.plist ios/Runner/PrivacyInfo.xcprivacy` and `flutter build ios --config-only --no-codesign` -> Expected: exit 0. Commit Task 1.

---

### Task 2: Core Domain Models, Pure Utilities, and SQLite `LocalDatabaseRepository`

**Files:**
- Create: `lib/utils/uuid_v4.dart`, `lib/utils/date_keys.dart`, `lib/utils/csv_codec.dart`, `lib/models/gratitude_entry.dart`, `lib/models/zen_session.dart`, `lib/models/dashboard_stats.dart`, `lib/services/local_database_repository.dart`
- Modify: `lib/models/rage_episode.dart`
- Test: `test/utils_test.dart`, `test/local_database_repository_test.dart`

**Interfaces:**
- Produces: `generateUuidV4()`, `DateKeys`, `CsvCodec.encodeEpisodes`, `TriggerCatalog`, `RageEpisode`, `GratitudeEntry`, `ZenSession`, `DashboardStats`, `UserPreferences`, `LocalDatabaseRepository`.

- [ ] **Step 1 (RED):** Write `test/utils_test.dart` (UUID v4 regex, ISO week Monday calculation, legacy `DD/MM/YYYY` parsing, XP curve/level math, RFC 4180 CSV escaping) and `test/local_database_repository_test.dart` (SQLite schema, legacy migration without level demotion, corrupt legacy resilience, 0-episode streak +15 XP, locked `goal_used` on `daily_goal` change, historical edit recalculation, ISO week/year chart isolation, atomic JSON backup/restore rejecting bad payloads and skipping `telemetry_outbox`).
- [ ] **Step 2:** Run `flutter test test/utils_test.dart test/local_database_repository_test.dart` -> Expected: FAIL (files not created yet).
- [ ] **Step 3 (GREEN):** Implement utilities, models, and `LocalDatabaseRepository` against `sqflite_common_ffi` support.
- [ ] **Step 4:** Run `flutter test test/utils_test.dart test/local_database_repository_test.dart` -> Expected: PASS (all tests green). Commit Task 2.

---

### Task 3: Supabase PostgreSQL Migration + Anonymous `TelemetrySyncService`

**Files:**
- Create: `supabase/migrations/20261130000000_init_anonymous_telemetry.sql`, `lib/models/telemetry_event.dart`, `lib/services/telemetry_sync_service.dart`
- Test: `test/telemetry_sync_service_test.dart`, `test/sql_migration_contract_test.dart`

**Interfaces:**
- Consumes: `LocalDatabaseRepository`, `TriggerCatalog`, `generateUuidV4()`
- Produces: `TelemetrySyncService` (`recordEpisodeIfOptedIn`, `recordZenSessionIfOptedIn`, `setOptIn`, `rotateCohortId`, `flushOutbox`), SQL RPCs `ingest_anonymous_events`, `delete_cohort_events`, view `v_ml_training_episodes`.

- [ ] **Step 1 (RED):** Write `test/telemetry_sync_service_test.dart` (opt-in false produces 0 outbox rows; opt-in true assigns monotonic `client_seq` & `minutes_since_prev_event`, maps custom triggers to `'custom'`, strips notes; offline batching preserves order; `MockClient` deletes rows on 200 and increments `attempts` on 500; empty Supabase defines are no-op; `setOptIn(false, deleteCloudData: true)` enqueues/calls `delete_cohort_events` and rotates cohort ID) and `test/sql_migration_contract_test.dart`.
- [ ] **Step 2:** Run `flutter test test/telemetry_sync_service_test.dart test/sql_migration_contract_test.dart` -> Expected: FAIL.
- [ ] **Step 3 (GREEN):** Create the PostgreSQL migration SQL and implement `telemetry_event.dart` + `telemetry_sync_service.dart`.
- [ ] **Step 4:** Run `flutter test test/telemetry_sync_service_test.dart test/sql_migration_contract_test.dart` -> Expected: PASS. Commit Task 3.

---

### Task 4: `LocalPatternCoachService` ($0) and `ExportService`

**Files:**
- Create: `lib/models/coach_models.dart`, `lib/services/coach_service.dart`, `lib/services/export_service.dart`
- Test: `test/coach_service_test.dart`

**Interfaces:**
- Consumes: `RageEpisode`, `ZenSession`, `CsvCodec`, `LocalDatabaseRepository`
- Produces: `CoachService`, `LocalPatternCoachService`, `CoachAdvice`, `PatternInsight`, `ExportService`.

- [ ] **Step 1 (RED):** Write `test/coach_service_test.dart` covering intensity tiers, peak 3-hour window, dominant trigger, recommended Zen pattern (`deep478` for `>= 7`), 7-episode insight gate, and `es`/`en` output, plus CSV/JSON export payload tests.
- [ ] **Step 2:** Run `flutter test test/coach_service_test.dart` -> Expected: FAIL.
- [ ] **Step 3 (GREEN):** Implement `coach_models.dart`, `coach_service.dart`, and `export_service.dart`.
- [ ] **Step 4:** Run `flutter test test/coach_service_test.dart` -> Expected: PASS. Commit Task 4.

---

### Task 5: Reactive `AngerClickController` and Material 3 Light/Dark Theme

**Files:**
- Create: `lib/services/anger_click_controller.dart`, `lib/theme/app_theme.dart`
- Test: `test/controller_test.dart`

**Interfaces:**
- Consumes: `LocalDatabaseRepository`, `TelemetrySyncService`, `CoachService`, `ExportService`
- Produces: `AngerClickController`, `AppTheme.light()`, `AppTheme.dark()`.

- [ ] **Step 1 (RED):** Write `test/controller_test.dart` covering `initialize`, onboarding/upgrade prompt flags, `addEpisode` + `isProtectiveCooldownActive` (`todayCount >= dailyGoal + 4`), gratitude edit + `resetAll`, `dismissPeriodicInsight`, settings mutations, and telemetry opt-in/delete flows.
- [ ] **Step 2:** Run `flutter test test/controller_test.dart` -> Expected: FAIL.
- [ ] **Step 3 (GREEN):** Implement `anger_click_controller.dart` and `app_theme.dart`.
- [ ] **Step 4:** Run `flutter test test/controller_test.dart` -> Expected: PASS. Commit Task 5.

---

### Task 6 & Task 7: Complete Production UI, Bug Fixes, New Screens, and Widget Flow Tests

**Files:**
- Rewrite/Modify: `lib/main.dart`, `lib/screens/home_screen.dart`, `lib/widgets/current_status_card.dart`, `lib/widgets/progress_card.dart`, `lib/widgets/charts_section.dart`, `lib/widgets/history_section.dart`, `lib/widgets/gratitude_card.dart`, `lib/widgets/note_modal.dart`, `lib/widgets/zen_modal.dart`, `lib/widgets/ai_coach_modal.dart`, `lib/widgets/intensity_ten_modal.dart`, `lib/widgets/warning_modal.dart`, `lib/widgets/onboarding_modal.dart`, `lib/widgets/reset_modal.dart`
- Create: `lib/screens/full_history_screen.dart`, `lib/screens/settings_screen.dart`, `lib/widgets/telemetry_consent_dialog.dart`, `lib/widgets/pattern_insight_card.dart`
- Delete obsolete files: `lib/models/app_state.dart`, `lib/services/data_manager.dart`, `lib/utils/date_utils.dart`, `test/widget_test.dart`
- Create Test: `test/widget_flows_test.dart`

**Interfaces:**
- Consumes: `AngerClickController`, `AppTheme`, `AppLocalizations`

- [ ] **Step 1 (RED):** Write `test/widget_flows_test.dart` covering: onboarding + privacy opt-in; legacy upgraded user one-time consent dialog; intensity 10 modal (single pop, `HomeScreen` stays mounted); Protective Cooldown (`WarningModal` -> `ZenModal` or `"Log Anyway"`); `ZenModal` rapid close with 0 pending timers; Gratitude save + edit + `ResetModal` clearing UI with 0 double-pop; live ES/EN and Dark Mode switching; `FullHistoryScreen` filter, edit, and delete.
- [ ] **Step 2:** Run `flutter test test/widget_flows_test.dart` -> Expected: FAIL.
- [ ] **Step 3 (GREEN):** Implement all screens and widgets cleanly with zero `.withOpacity()`, `SafeArea`, and proper `mounted` checks; remove obsolete `data_manager.dart`, `app_state.dart`, `date_utils.dart`, and broken `test/widget_test.dart`.
- [ ] **Step 4:** Run `flutter analyze --fatal-infos` and `flutter test` -> Expected: `No issues found!` and 100% tests passing. Commit Task 6/7.

---

### Task 8: Store Launch Checklist, README, CI Workflow, Whole-Branch Review, and Fast-Forward Merge

**Files:**
- Create: `docs/store-launch-checklist.md`, `.github/workflows/ci.yml`
- Modify: `README.md`

- [ ] **Step 1:** Create `docs/store-launch-checklist.md` (Supabase provisioning, ML CSV export SQL, Apple App Privacy & Google Play Data Safety tables, ES/EN Privacy Policy template, Android keystore + iOS IPA build commands), `.github/workflows/ci.yml`, and update `README.md`. Commit Task 8.
- [ ] **Step 2:** Dispatch a fresh `research` subagent for independent whole-branch review of `git diff main..HEAD` against the spec and Review Focus; fix any Critical/Important findings via TDD (`RED -> GREEN`).
- [ ] **Step 3:** Remove `.superpowers/` scratch directory, fast-forward merge `feat/production-v2` into `main`, delete feature branch, and run full verification (`flutter gen-l10n`, `flutter analyze --fatal-infos`, `flutter test`, `flutter build ios --config-only --no-codesign`, `plutil -lint`, `git status`).
