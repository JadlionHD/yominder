import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'data/repositories/category_repository.dart';
import 'data/services/notification_service.dart';
import 'ui/core/theme/app_theme.dart';
import 'ui/features/calendar/views/calendar_view.dart';
import 'ui/features/day/views/day_view.dart';
import 'ui/features/reminder_form/views/reminder_form_view.dart';
import 'ui/features/history/views/history_view.dart';
import 'ui/features/categories/views/category_management_view.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  await NotificationService.instance.initialize();
  await NotificationService.instance.requestPermissions();
  await CategoryRepository().seedDefaults();

  runApp(const YoMinderApp());
}

class YoMinderApp extends StatelessWidget {
  const YoMinderApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'YoMinder',
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system,
      routerConfig: _router,
      debugShowCheckedModeBanner: false,
    );
  }
}

final _router = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => const CalendarView(),
    ),
    GoRoute(
      path: '/day/:date',
      builder: (context, state) {
        final dateStr = state.pathParameters['date']!;
        final date = DateTime.parse(dateStr);
        return DayView(date: date);
      },
    ),
    GoRoute(
      path: '/reminder/add',
      builder: (context, state) {
        final dateStr = state.uri.queryParameters['date'];
        final date = dateStr != null ? DateTime.parse(dateStr) : null;
        return ReminderFormView(initialDate: date);
      },
    ),
    GoRoute(
      path: '/reminder/edit/:id',
      builder: (context, state) {
        final id = int.parse(state.pathParameters['id']!);
        return ReminderFormView(reminderId: id);
      },
    ),
    GoRoute(
      path: '/history',
      builder: (context, state) => const HistoryView(),
    ),
    GoRoute(
      path: '/categories',
      builder: (context, state) => const CategoryManagementView(),
    ),
  ],
);
