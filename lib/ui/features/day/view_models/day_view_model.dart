import 'package:flutter/material.dart';
import '../../../../domain/models/reminder.dart';
import '../../../../data/repositories/reminder_repository.dart';
import '../../../../data/services/notification_service.dart';

class DayViewModel extends ChangeNotifier {
  final ReminderRepository _reminderRepository = ReminderRepository();
  final NotificationService _notificationService = NotificationService.instance;
  
  List<Reminder> _reminders = [];
  Priority? _filterPriority;
  bool _isLoading = false;

  List<Reminder> get reminders => _filterPriority == null
      ? _reminders
      : _reminders.where((r) => r.priority == _filterPriority).toList();
  Priority? get filterPriority => _filterPriority;
  bool get isLoading => _isLoading;

  Future<void> loadRemindersForDate(DateTime date) async {
    _isLoading = true;
    notifyListeners();

    _reminders = await _reminderRepository.getByDate(date);

    _isLoading = false;
    notifyListeners();
  }

  void setFilterPriority(Priority? priority) {
    _filterPriority = priority;
    notifyListeners();
  }

  Future<void> deleteReminder(int id) async {
    await _reminderRepository.delete(id);
    await _notificationService.cancelNotification(id);
    _reminders.removeWhere((r) => r.id == id);
    notifyListeners();
  }
}
