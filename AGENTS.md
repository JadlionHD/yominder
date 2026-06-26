# AGENTS.md

## Project Overview
**YoMinder** - A Flutter-based reminder calendar application with local notifications, CRUD operations, and calendar integration.

## Tech Stack
- **Framework**: Flutter 3.12.2
- **Database**: sqflite 2.4.3 (SQLite)
- **Routing**: go_router 17.3.0
- **Notifications**: flutter_local_notifications 22.0.1
- **Calendar UI**: table_calendar 3.2.0
- **State Management**: ChangeNotifier (MVVM pattern)
- **Timezone**: timezone 0.11.0

## Architecture
```
lib/
├── domain/models/          # Business models (Reminder, Category)
├── data/
│   ├── services/          # DatabaseService, NotificationService
│   └── repositories/      # ReminderRepository, CategoryRepository
└── ui/
    ├── core/theme/        # AppTheme (Material 3)
    └── features/          # Feature-based UI (Calendar, Day, Form, etc.)
```

**Pattern**: MVVM with Repository pattern
- **View**: Stateful widgets
- **ViewModel**: ChangeNotifier for state management
- **Repository**: Data access layer
- **Service**: System integrations (DB, Notifications)

## Key Features
1. **Calendar View**: Month view with event markers
2. **Day View**: List of reminders with priority filters
3. **Reminder CRUD**: Create, read, update, delete reminders
4. **Categories**: Default + custom categories with colors
5. **Notifications**: Scheduled with action buttons (Remind Later, Done)
6. **History**: Archive of completed reminders
7. **Priority**: High, Medium, Low with visual indicators

## Database Schema
```sql
categories (id, name, color, is_default)
reminders (id, title, description, date_time, category_id, priority, is_completed, completed_at, created_at)
```

## Important Notes
- **Android 13+**: Requires SCHEDULE_EXACT_ALARM permission
- **Notifications**: Use AndroidScheduleMode.exactAllowWhileIdle
- **Timezone**: Initialize with tz.initializeTimeZones() in main
- **Desugaring**: Requires desugar_jdk_libs 2.1.4+ in build.gradle.kts

## Common Tasks
- Add new feature: Create in `ui/features/[feature_name]/`
- Add model: Create in `domain/models/`
- Add repository method: Update in `data/repositories/`
- Modify theme: Edit `ui/core/theme/app_theme.dart`

## Dependencies Management
- Run `flutter pub get` after pubspec changes
- Run `flutter clean` if build issues occur
- Check `flutter analyze` for linting errors

## Testing
- Unit tests: Test repositories and services
- Widget tests: Test UI components
- Integration tests: Test end-to-end flows

## Performance Considerations
- Use indexes on frequently queried DB columns
- Limit calendar event loading to visible month
- Cancel old notifications when rescheduling
- Dispose controllers in ViewModels
