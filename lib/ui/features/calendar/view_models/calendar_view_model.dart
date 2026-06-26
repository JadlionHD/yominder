import 'package:flutter/material.dart';
import '../../../../domain/models/reminder.dart';
import '../../../../data/repositories/reminder_repository.dart';

class CalendarViewModel extends ChangeNotifier {
  final ReminderRepository _reminderRepository = ReminderRepository();
  
  DateTime _focusedDay = DateTime.now();
  DateTime _selectedDay = DateTime.now();
  Map<DateTime, List<Reminder>> _events = {};
  bool _isLoading = false;

  DateTime get focusedDay => _focusedDay;
  DateTime get selectedDay => _selectedDay;
  Map<DateTime, List<Reminder>> get events => _events;
  bool get isLoading => _isLoading;

  Future<void> loadRemindersForMonth(DateTime month) async {
    _isLoading = true;
    notifyListeners();

    final firstDay = DateTime(month.year, month.month, 1);
    final lastDay = DateTime(month.year, month.month + 1, 0, 23, 59, 59);

    final reminders = await _reminderRepository.getByDateRange(firstDay, lastDay);
    
    _events = {};
    for (final reminder in reminders) {
      final date = DateTime(
        reminder.dateTime.year,
        reminder.dateTime.month,
        reminder.dateTime.day,
      );
      _events[date] = [...(_events[date] ?? []), reminder];
    }

    _isLoading = false;
    notifyListeners();
  }

  void setFocusedDay(DateTime day) {
    _focusedDay = day;
    notifyListeners();
  }

  void setSelectedDay(DateTime day) {
    _selectedDay = day;
    notifyListeners();
  }

  List<Reminder> getEventsForDay(DateTime day) {
    final date = DateTime(day.year, day.month, day.day);
    return _events[date] ?? [];
  }
}
