import 'package:flutter/material.dart';
import '../../../../domain/models/reminder.dart';
import '../../../../domain/models/category.dart';
import '../../../../data/repositories/reminder_repository.dart';
import '../../../../data/repositories/category_repository.dart';
import '../../../../data/services/notification_service.dart';

class ReminderFormViewModel extends ChangeNotifier {
  final ReminderRepository _reminderRepository = ReminderRepository();
  final CategoryRepository _categoryRepository = CategoryRepository();
  final NotificationService _notificationService = NotificationService.instance;

  final titleController = TextEditingController();
  final descriptionController = TextEditingController();
  
  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;
  Category? _selectedCategory;
  Priority _selectedPriority = Priority.medium;
  List<Category> _categories = [];
  bool _isLoading = false;
  String? _errorMessage;
  Reminder? _editingReminder;

  DateTime? get selectedDate => _selectedDate;
  TimeOfDay? get selectedTime => _selectedTime;
  Category? get selectedCategory => _selectedCategory;
  Priority get selectedPriority => _selectedPriority;
  List<Category> get categories => _categories;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isEditMode => _editingReminder != null;

  Future<void> initialize({int? reminderId, DateTime? initialDate}) async {
    _isLoading = true;
    notifyListeners();

    _categories = await _categoryRepository.getAll();

    if (reminderId != null) {
      _editingReminder = await _reminderRepository.getById(reminderId);
      if (_editingReminder != null) {
        titleController.text = _editingReminder!.title;
        descriptionController.text = _editingReminder!.description ?? '';
        _selectedDate = _editingReminder!.dateTime;
        _selectedTime = TimeOfDay.fromDateTime(_editingReminder!.dateTime);
        _selectedPriority = _editingReminder!.priority;
        _selectedCategory = _categories.firstWhere(
          (c) => c.id == _editingReminder!.categoryId,
          orElse: () => _categories.first,
        );
      }
    } else if (initialDate != null) {
      _selectedDate = initialDate;
      _selectedTime = TimeOfDay.now();
    }

    _isLoading = false;
    notifyListeners();
  }

  void setDate(DateTime date) {
    _selectedDate = date;
    notifyListeners();
  }

  void setTime(TimeOfDay time) {
    _selectedTime = time;
    notifyListeners();
  }

  void setCategory(Category category) {
    _selectedCategory = category;
    notifyListeners();
  }

  void setPriority(Priority priority) {
    _selectedPriority = priority;
    notifyListeners();
  }

  bool validate() {
    _errorMessage = null;

    if (titleController.text.trim().isEmpty) {
      _errorMessage = 'Title is required';
      notifyListeners();
      return false;
    }

    if (_selectedDate == null) {
      _errorMessage = 'Date is required';
      notifyListeners();
      return false;
    }

    if (_selectedTime == null) {
      _errorMessage = 'Time is required';
      notifyListeners();
      return false;
    }

    final dateTime = DateTime(
      _selectedDate!.year,
      _selectedDate!.month,
      _selectedDate!.day,
      _selectedTime!.hour,
      _selectedTime!.minute,
    );

    if (dateTime.isBefore(DateTime.now()) && _editingReminder == null) {
      _errorMessage = 'Cannot schedule reminder in the past';
      notifyListeners();
      return false;
    }

    return true;
  }

  Future<bool> save() async {
    if (!validate()) return false;

    _isLoading = true;
    notifyListeners();

    try {
      final dateTime = DateTime(
        _selectedDate!.year,
        _selectedDate!.month,
        _selectedDate!.day,
        _selectedTime!.hour,
        _selectedTime!.minute,
      );

      final reminder = Reminder(
        id: _editingReminder?.id,
        title: titleController.text.trim(),
        description: descriptionController.text.trim().isEmpty 
            ? null 
            : descriptionController.text.trim(),
        dateTime: dateTime,
        categoryId: _selectedCategory?.id,
        priority: _selectedPriority,
        createdAt: _editingReminder?.createdAt ?? DateTime.now(),
      );

      if (isEditMode) {
        await _notificationService.cancelNotification(_editingReminder!.id!);
        await _reminderRepository.update(reminder);
        await _notificationService.scheduleNotification(reminder);
      } else {
        final id = await _reminderRepository.create(reminder);
        final savedReminder = reminder.copyWith(id: id);
        await _notificationService.scheduleNotification(savedReminder);
      }

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Failed to save reminder: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  @override
  void dispose() {
    titleController.dispose();
    descriptionController.dispose();
    super.dispose();
  }
}
