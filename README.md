# Anger Click - Flutter App

A Flutter application to track anger episodes and improve emotional control.

## Features

- Track anger episodes with intensity, notes, and triggers
- View statistics: daily, weekly, monthly, yearly
- Progress tracking with daily limits
- Streak system
- Level/XP system
- Interactive charts (trends and triggers)
- Gratitude journal
- Zen mode (breathing exercises)
- Onboarding flow

## Getting Started

### Prerequisites

- Flutter SDK (3.0.0 or higher)
- Android Studio or VS Code with Flutter extensions
- Android SDK (minimum SDK 21)

### Installation

1. Navigate to the app directory:
   ```bash
   cd app
   ```

2. Get Flutter dependencies:
   ```bash
   flutter pub get
   ```

3. Run the app:
   ```bash
   flutter run
   ```

### Building APK

To build an APK for release:

```bash
flutter build apk --release
```

The APK will be generated at:
```
app/build/app/outputs/flutter-apk/app-release.apk
```

### Building App Bundle (for Play Store)

To build an App Bundle:

```bash
flutter build appbundle --release
```

## Project Structure

```
lib/
  ├── main.dart              # App entry point
  ├── models/                # Data models
  │   ├── app_state.dart
  │   └── rage_episode.dart
  ├── screens/               # App screens
  │   └── home_screen.dart
  ├── services/              # Business logic
  │   └── data_manager.dart
  ├── utils/                 # Utility functions
  │   └── date_utils.dart
  └── widgets/               # Reusable widgets
      ├── charts_section.dart
      ├── current_status_card.dart
      ├── gratitude_card.dart
      ├── history_section.dart
      ├── note_modal.dart
      ├── onboarding_modal.dart
      ├── progress_card.dart
      ├── reset_modal.dart
      ├── warning_modal.dart
      └── zen_modal.dart
```

## Dependencies

- `flutter`: SDK
- `shared_preferences`: Local data persistence
- `fl_chart`: Charts and graphs
- `intl`: Internationalization and date formatting
- `http`: HTTP requests (for future AI features)

## License

This project is for personal use.

