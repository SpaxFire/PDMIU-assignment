import 'package:flutter/material.dart';
import 'package:medical_calendar/models/event.dart';
import 'package:medical_calendar/models/event_time.dart';
import 'package:medical_calendar/models/recurrence_rule.dart';
import 'package:medical_calendar/utils/formatting.dart';
import 'package:medical_calendar/utils/recurrence_validator.dart';
import 'package:medical_calendar/widgets/event_basic_info.dart';
import 'package:medical_calendar/widgets/recurrence_end_picker.dart';
import 'package:medical_calendar/widgets/recurrence_rule_picker.dart';
import 'package:medical_calendar/widgets/recurrence_toggle.dart';
import 'package:medical_calendar/widgets/start_date_picker.dart';
import 'package:medical_calendar/widgets/time_range_form_field.dart';
import 'package:table_calendar/table_calendar.dart';

class CreateEventPage extends StatefulWidget {
  final DateTime selectedDay;

  const CreateEventPage({super.key, required this.selectedDay});

  @override
  State<CreateEventPage> createState() => _CreateEventPageState();
}

class _CreateEventPageState extends State<CreateEventPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;

  final TextEditingController _occurrencesController = TextEditingController(text: '1');
  final FocusNode _occurrencesFocus = FocusNode();
  // This method is guaranteed to be called exactly once, when the state object is first created.
  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController();
    _descriptionController = TextEditingController();

    startDate = widget.selectedDay;
    dayOfMonth = widget.selectedDay.day;
  }

  // This method is guaranteed to be called exactly once, when the state object is being disposed.
  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();

    _occurrencesController.dispose();
    _occurrencesFocus.dispose();
    super.dispose();
  }

  // Basic info
  String title = '';
  String? description;

  late DateTime startDate;

  TimeOfDay? startTime;
  TimeOfDay? endTime;

  // Recurrence
  bool isRecurring = false;
  RecurrenceType recurrenceType = RecurrenceType.daily;
  int interval = 1;

  Set<int> weekdays = {};
  int? dayOfMonth;

  RecurrenceEndType endType = RecurrenceEndType.never;
  DateTime? recurrenceEndDate;
  int? maxOccurrences = 1;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Creazione evento')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            EventBasicInfo(
              titleController: _titleController,
              descriptionController: _descriptionController,
            ),

            const SizedBox(height: 16),
            const Divider(),
            StartDatePicker(
              startDate: startDate,
              maxStartDate: isRecurring && endType == RecurrenceEndType.onDate
                  ? recurrenceEndDate
                  : null,
              onDateChanged: (d) => setState(() {
                startDate = d;
                dayOfMonth = d.day;

                if (recurrenceEndDate != null && recurrenceEndDate!.isBefore(d)) {
                  recurrenceEndDate = d;
                }
              }),
            ),

            const SizedBox(height: 8),
            TimeRangeFormField(
              startTime: startTime,
              endTime: endTime,
              onStartChanged: (t) => setState(() => startTime = t),
              onEndChanged: (t) => setState(() => endTime = t),
            ),

            const Divider(),
            RecurrenceToggle(
              value: isRecurring,
              onChanged: (v) => setState(() {
                isRecurring = v;
                recurrenceEndDate = recurrenceEndDate ?? startDate;
                maxOccurrences = maxOccurrences ?? 1;
              }),
            ),
            const SizedBox(height: 12),

            if (isRecurring) ...[
              RecurrenceRulePicker(
                interval: interval,
                recurrenceType: recurrenceType,
                dayOfMonth: dayOfMonth,
                weekdays: weekdays,
                onIntervalChanged: (v) => setState(() => interval = v),
                onRecurrenceTypeChanged: (v) => setState(() => recurrenceType = v),
                onDayOfMonthChanged: (v) => setState(() => dayOfMonth = v),
                onWeekdaysChanged: (v) => setState(() => weekdays = v),
              ),

              const SizedBox(height: 12),
              const Divider(),
              const SizedBox(height: 12),

              RecurrenceEndPicker(
                endType: endType,
                recurrenceEndDate: recurrenceEndDate,
                maxOccurrences: maxOccurrences,
                startDate: startDate,
                onEndTypeChanged: (v) => setState(() => endType = v),
                onDateChanged: (d) => setState(() => recurrenceEndDate = d),
                onOccurrencesChanged: (n) => setState(() => maxOccurrences = n),
              ),
            ],

            const SizedBox(height: 24),
            _saveButton(),
          ],
        ),
      ),
    );
  }
  // ─────────────────────────────────────────────
  // SAVE
  // ─────────────────────────────────────────────

  Widget _saveButton() {
    return ElevatedButton(
      onPressed: _save,
      style: ElevatedButtonTheme.of(context).style,
      child: const Text('Crea evento'),
    );
  }

  void _save() {
    if (!_formKey.currentState!.validate()) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Il campo titolo è obbligatorio")));
      return;
    }

    final title = _titleController.text.trim();
    final description = _descriptionController.text.isEmpty ? null : _descriptionController.text;

    // Normalize times
    if (startTime != null && endTime != null) {
      final start = startTime!.hour * 60 + startTime!.minute;
      final end = endTime!.hour * 60 + endTime!.minute;
      if (end == start) {
        endTime = null; // event at a specific time
      }
    }
    if (isRecurring && endType == RecurrenceEndType.onDate) {
      final error = validateRecurrence(
        type: recurrenceType,
        start: startDate,
        end: recurrenceEndDate!,
        weekdays: weekdays,
        dayOfMonth: dayOfMonth,
      );

      if (error != null) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error)));
        return;
      }
    }
    if (isRecurring && endType == RecurrenceEndType.onDate) {
      final error = validateRecurrence(
        type: recurrenceType,
        start: startDate,
        end: recurrenceEndDate!,
        weekdays: weekdays,
        dayOfMonth: dayOfMonth,
      );

      if (error != null) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error)));
        return;
      } else if (recurrenceType == RecurrenceType.daily &&
          interval == 1 &&
          isSameDay(normalize(recurrenceEndDate!), normalize(startDate))) {
        recurrenceEndDate = null; // single occurrence
        isRecurring = false;
      }
    }

    final event = Event(
      id: UniqueKey().toString(),
      title: title,
      description: description,
      date: normalize(startDate),
      time: startTime != null ? EventTime(start: startTime!, end: endTime) : null,
      recurrence: isRecurring
          ? RecurrenceRule(
              type: recurrenceType,
              interval: interval,
              weekdays: weekdays.isEmpty ? null : weekdays,
              dayOfMonth: recurrenceType == RecurrenceType.monthly ? dayOfMonth : null,
              startDate: normalize(startDate),
              endDate: endType == RecurrenceEndType.onDate ? normalize(recurrenceEndDate!) : null,
              maxOccurrences: endType == RecurrenceEndType.afterOccurrences ? maxOccurrences : null,
            )
          : null,
    );

    if (!mounted) return;
    Navigator.pop(context, event);
  }
}
