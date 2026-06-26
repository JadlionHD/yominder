# YoMinder

A Flutter reminder calendar app with local notifications.

## Features

- 📅 Calendar view with event markers
- 🔔 Local notifications with action buttons
- 🎨 Custom categories with colors
- 🔍 Priority filtering (High, Medium, Low)
- 📜 History of completed reminders
- 🌙 Dark/Light theme support

## Requirements

- Flutter 3.12.2 or higher
- Android SDK (minSdk 21, targetSdk 34)
- Android 13+ for exact alarm permissions

## Getting Started

### 1. Clone and Install Dependencies

```bash
git clone <repository-url>
cd yominder
flutter pub get
```

### 2. Run the App

```bash
flutter run
```

### 3. Build APK

```bash
flutter build apk --release
```

## Permissions

The app requires the following Android permissions:
- `SCHEDULE_EXACT_ALARM` - For exact notification timing
- `POST_NOTIFICATIONS` - For displaying notifications
- `RECEIVE_BOOT_COMPLETED` - For notification persistence after reboot
- `VIBRATE` - For notification vibration

These permissions are requested automatically on first launch.

## Tech Stack

- **Framework**: Flutter 3.12.2
- **Database**: sqflite 2.4.3
- **Routing**: go_router 17.3.0
- **Notifications**: flutter_local_notifications 22.0.1
- **Calendar**: table_calendar 3.2.0
- **State Management**: ChangeNotifier (MVVM)

## Project Structure

```
lib/
├── domain/models/          # Business models
├── data/
│   ├── services/          # Database & Notification services
│   └── repositories/      # Data repositories
└── ui/
    ├── core/theme/        # App theme
    └── features/          # Feature screens
```

## Development

### Adding a Reminder
1. Tap the "+" button
2. Fill in title, date, time, category, and priority
3. Save - notification will be scheduled

### Notification Actions
- **Remind Me Later**: Reschedules +5 minutes
- **Done**: Marks as completed and moves to history

### Common Commands

```bash
flutter clean              # Clean build
flutter pub get            # Update dependencies
flutter analyze            # Check code quality
flutter test               # Run tests
```

## Troubleshooting

### Build Failed: Core library desugaring required
Already configured in `android/app/build.gradle.kts`. If issue persists:
```bash
flutter clean
flutter pub get
flutter run
```

### Notifications not working
1. Check if exact alarm permission is granted in Settings
2. Ensure notification permission is enabled
3. Verify timezone initialization in main.dart

### Database issues
```bash
flutter clean
# Then uninstall app from device
flutter run
```
