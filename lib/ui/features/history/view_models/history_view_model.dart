import 'package:flutter/material.dart';
import '../../../../domain/models/reminder.dart';
import '../../../../data/repositories/reminder_repository.dart';

class HistoryViewModel extends ChangeNotifier {
  final ReminderRepository _reminderRepository = ReminderRepository();
  
  List<Reminder> _reminders = [];
  String _searchQuery = '';
  bool _isLoading = false;

  List<Reminder> get reminders => _reminders;
  bool get isLoading => _isLoading;
  
  List<Reminder> get filteredReminders {
    if (_searchQuery.isEmpty) return _reminders;
    
    final query = _searchQuery.toLowerCase();
    return _reminders.where((reminder) {
      return reminder.title.toLowerCase().contains(query) ||
             (reminder.description?.toLowerCase().contains(query) ?? false);
    }).toList();
  }

  Future<void> loadHistory() async {
    _isLoading = true;
    notifyListeners();

    _reminders = await _reminderRepository.getCompleted();

    _isLoading = false;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }
}
