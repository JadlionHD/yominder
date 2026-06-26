import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../../domain/models/reminder.dart';
import '../view_models/reminder_form_view_model.dart';

class ReminderFormView extends StatefulWidget {
  final int? reminderId;
  final DateTime? initialDate;

  const ReminderFormView({
    super.key,
    this.reminderId,
    this.initialDate,
  });

  @override
  State<ReminderFormView> createState() => _ReminderFormViewState();
}

class _ReminderFormViewState extends State<ReminderFormView> {
  final _formKey = GlobalKey<FormState>();
  final _viewModel = ReminderFormViewModel();

  @override
  void initState() {
    super.initState();
    _viewModel.initialize(
      reminderId: widget.reminderId,
      initialDate: widget.initialDate,
    );
    _viewModel.addListener(_onViewModelChanged);
  }

  @override
  void dispose() {
    _viewModel.removeListener(_onViewModelChanged);
    _viewModel.dispose();
    super.dispose();
  }

  void _onViewModelChanged() {
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_viewModel.isEditMode ? 'Edit Reminder' : 'Add Reminder'),
      ),
      body: _viewModel.isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (_viewModel.errorMessage != null)
                      Container(
                        padding: const EdgeInsets.all(12),
                        margin: const EdgeInsets.only(bottom: 16),
                        decoration: BoxDecoration(
                          color: Colors.red.shade100,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          _viewModel.errorMessage!,
                          style: TextStyle(color: Colors.red.shade900),
                        ),
                      ),
                    TextFormField(
                      controller: _viewModel.titleController,
                      decoration: const InputDecoration(
                        labelText: 'Title',
                        border: OutlineInputBorder(),
                      ),
                      maxLength: 100,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Title is required';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _viewModel.descriptionController,
                      decoration: const InputDecoration(
                        labelText: 'Description (Optional)',
                        border: OutlineInputBorder(),
                      ),
                      maxLines: 3,
                      maxLength: 500,
                    ),
                    const SizedBox(height: 16),
                    ListTile(
                      title: const Text('Date'),
                      subtitle: Text(
                        _viewModel.selectedDate != null
                            ? DateFormat('EEEE, MMM d, y').format(_viewModel.selectedDate!)
                            : 'Select date',
                      ),
                      trailing: const Icon(Icons.calendar_today),
                      onTap: _selectDate,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                        side: BorderSide(color: Colors.grey.shade300),
                      ),
                    ),
                    const SizedBox(height: 16),
                    ListTile(
                      title: const Text('Time'),
                      subtitle: Text(
                        _viewModel.selectedTime != null
                            ? _viewModel.selectedTime!.format(context)
                            : 'Select time',
                      ),
                      trailing: const Icon(Icons.access_time),
                      onTap: _selectTime,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                        side: BorderSide(color: Colors.grey.shade300),
                      ),
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField(
                      initialValue: _viewModel.selectedCategory,
                      decoration: const InputDecoration(
                        labelText: 'Category',
                        border: OutlineInputBorder(),
                      ),
                      items: _viewModel.categories.map((category) {
                        return DropdownMenuItem(
                          value: category,
                          child: Row(
                            children: [
                              Container(
                                width: 16,
                                height: 16,
                                decoration: BoxDecoration(
                                  color: category.color,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(category.name),
                            ],
                          ),
                        );
                      }).toList(),
                      onChanged: (value) {
                        if (value != null) _viewModel.setCategory(value);
                      },
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Priority',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                    ),
                    const SizedBox(height: 8),
                    SegmentedButton<Priority>(
                      selected: {_viewModel.selectedPriority},
                      onSelectionChanged: (Set<Priority> selection) {
                        _viewModel.setPriority(selection.first);
                      },
                      segments: const [
                        ButtonSegment(
                          value: Priority.low,
                          label: Text('Low'),
                          icon: Icon(Icons.outlined_flag),
                        ),
                        ButtonSegment(
                          value: Priority.medium,
                          label: Text('Medium'),
                          icon: Icon(Icons.flag_outlined),
                        ),
                        ButtonSegment(
                          value: Priority.high,
                          label: Text('High'),
                          icon: Icon(Icons.flag),
                        ),
                      ],
                    ),
                    const SizedBox(height: 32),
                    ElevatedButton(
                      onPressed: _save,
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: Text(_viewModel.isEditMode ? 'Update' : 'Save'),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  Future<void> _selectDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _viewModel.selectedDate ?? DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (date != null) {
      _viewModel.setDate(date);
    }
  }

  Future<void> _selectTime() async {
    final time = await showTimePicker(
      context: context,
      initialTime: _viewModel.selectedTime ?? TimeOfDay.now(),
    );
    if (time != null) {
      _viewModel.setTime(time);
    }
  }

  Future<void> _save() async {
    if (_formKey.currentState!.validate()) {
      final success = await _viewModel.save();
      if (success && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_viewModel.isEditMode
                ? 'Reminder updated'
                : 'Reminder created'),
          ),
        );
        context.pop();
      }
    }
  }
}
