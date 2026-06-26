import 'package:flutter_local_notifications/flutter_local_notifications.dart' hide Priority;
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import '../../domain/models/reminder.dart';
import '../repositories/reminder_repository.dart';

class NotificationService {
  static final NotificationService instance = NotificationService._init();
  final FlutterLocalNotificationsPlugin _notifications = FlutterLocalNotificationsPlugin();
  final ReminderRepository _reminderRepository = ReminderRepository();

  NotificationService._init();

  Future<void> initialize() async {
    tz.initializeTimeZones();
    
    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _notifications.initialize(
      settings: initSettings,
      onDidReceiveNotificationResponse: _onNotificationTap,
    );

    await _createNotificationChannel();
  }

  Future<void> _createNotificationChannel() async {
    const androidChannel = AndroidNotificationChannel(
      'reminders_channel',
      'Reminders',
      description: 'Notifications for reminders',
      importance: Importance.high,
      enableVibration: true,
      playSound: true,
    );

    await _notifications
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(androidChannel);
  }

  Future<bool> requestPermissions() async {
    final android = _notifications.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    final ios = _notifications.resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>();

    if (android != null) {
      final exactAlarmPermission = await android.requestExactAlarmsPermission();
      final notificationPermission = await android.requestNotificationsPermission();
      return (exactAlarmPermission ?? false) && (notificationPermission ?? false);
    }

    final iosGranted = await ios?.requestPermissions(
      alert: true,
      badge: true,
      sound: true,
    ) ?? false;

    return iosGranted;
  }

  Future<void> scheduleNotification(Reminder reminder) async {
    if (reminder.id == null) return;

    final scheduledDate = tz.TZDateTime.from(reminder.dateTime, tz.local);

    await _notifications.zonedSchedule(
      id: reminder.id!,
      title: reminder.title,
      body: reminder.description ?? 'Reminder notification',
      scheduledDate: scheduledDate,
      notificationDetails: _notificationDetails(),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      payload: '${reminder.id}',
    );
  }

  NotificationDetails _notificationDetails() {
    return const NotificationDetails(
      android: AndroidNotificationDetails(
        'reminders_channel',
        'Reminders',
        channelDescription: 'Notifications for reminders',
        importance: Importance.high,
        actions: <AndroidNotificationAction>[
          AndroidNotificationAction(
            'remind_later',
            'Remind Me Later',
            showsUserInterface: true,
          ),
          AndroidNotificationAction(
            'done',
            'Done',
            showsUserInterface: true,
          ),
        ],
      ),
      iOS: DarwinNotificationDetails(
        categoryIdentifier: 'reminder_category',
      ),
    );
  }

  Future<void> cancelNotification(int id) async {
    await _notifications.cancel(id: id);
  }

  Future<void> rescheduleNotification(int id, DateTime newTime) async {
    final reminder = await _reminderRepository.getById(id);
    if (reminder == null) return;

    final updatedReminder = reminder.copyWith(dateTime: newTime);
    await _reminderRepository.update(updatedReminder);
    await scheduleNotification(updatedReminder);
  }

  void _onNotificationTap(NotificationResponse response) {
    _handleNotificationAction(response);
  }

  static void _handleNotificationAction(NotificationResponse response) async {
    final reminderId = int.tryParse(response.payload ?? '');
    if (reminderId == null) return;

    final reminderRepository = ReminderRepository();

    if (response.actionId == 'remind_later') {
      final newTime = DateTime.now().add(const Duration(minutes: 5));
      final reminder = await reminderRepository.getById(reminderId);
      if (reminder != null) {
        final updatedReminder = reminder.copyWith(dateTime: newTime);
        await reminderRepository.update(updatedReminder);
        await NotificationService.instance.scheduleNotification(updatedReminder);
      }
    } else if (response.actionId == 'done') {
      await reminderRepository.markAsCompleted(reminderId);
      await NotificationService.instance.cancelNotification(reminderId);
    }
  }
}
