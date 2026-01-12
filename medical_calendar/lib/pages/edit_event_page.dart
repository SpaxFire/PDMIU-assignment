import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:medical_calendar/models/event.dart';
import 'package:medical_calendar/models/event_time.dart';
import 'package:medical_calendar/models/recurrence_rule.dart';
import 'package:medical_calendar/providers.dart';
import 'package:medical_calendar/utils/formatting.dart';
import 'package:medical_calendar/utils/recurrence_validator.dart';
import 'package:medical_calendar/widgets/event_basic_info.dart';
import 'package:medical_calendar/widgets/recurrence_end_picker.dart';
import 'package:medical_calendar/widgets/recurrence_rule_picker.dart';
import 'package:medical_calendar/widgets/recurrence_toggle.dart';
import 'package:medical_calendar/widgets/start_date_picker.dart';
import 'package:medical_calendar/widgets/time_range_form_field.dart';
import 'package:table_calendar/table_calendar.dart';

// This assumes you have a Riverpod provider like:
// final eventProviderById = Provider.family<Event?, String>((ref, id) => ...);

class EditEventPage extends ConsumerStatefulWidget {
  final String eventId;

  const EditEventPage({super.key, required this.eventId});

  @override
  ConsumerState<EditEventPage> createState() => _EditEventPageState();
}

class _EditEventPageState extends ConsumerState<EditEventPage> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;

  // Optional recurrence controllers (interval / dayOfMonth)
  final TextEditingController _intervalController = TextEditingController();
  final TextEditingController _dayOfMonthController = TextEditingController();

  // Basic event data
  DateTime? startDate;
  TimeOfDay? startTime;
  TimeOfDay? endTime;

  // Recurrence
  bool isRecurring = false;
  RecurrenceType recurrenceType = RecurrenceType.daily;
  int interval = 1;
  int? dayOfMonth;
  Set<int> weekdays = {};
  RecurrenceEndType endType = RecurrenceEndType.never;
  DateTime? recurrenceEndDate;
  int? maxOccurrences;

  @override
  void initState() {
    super.initState();

    // Read event from provider
    final event = ref.read(eventByIdProvider(widget.eventId));
    if (event != null) {
      _titleController = TextEditingController(text: event.title);
      _descriptionController = TextEditingController(text: event.description ?? '');
      startDate = event.date;
      if (event.time != null) {
        startTime = event.time!.start;
        endTime = event.time!.end;
      }

      if (event.recurrence != null) {
        isRecurring = true;
        recurrenceType = event.recurrence!.type;
        interval = event.recurrence!.interval;
        _intervalController.text = interval.toString();
        dayOfMonth = event.recurrence != null && event.recurrence!.dayOfMonth != null
            ? event.recurrence!.dayOfMonth
            : startDate!.day;
        if (dayOfMonth != null) {
          _dayOfMonthController.text = dayOfMonth.toString();
        }
        weekdays = event.recurrence!.weekdays ?? {};
        endType = event.recurrence!.endDate != null
            ? RecurrenceEndType.onDate
            : event.recurrence!.maxOccurrences != null
            ? RecurrenceEndType.afterOccurrences
            : RecurrenceEndType.never;
        recurrenceEndDate = event.recurrence!.endDate ?? startDate!;
        maxOccurrences = event.recurrence!.maxOccurrences ?? 1;
      }
    } else {
      // If the event isn't found, initialize empty controllers
      _titleController = TextEditingController();
      _descriptionController = TextEditingController();
      startDate = DateTime.now();
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _intervalController.dispose();
    _dayOfMonthController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Modifica evento')),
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
              startDate: startDate!,
              maxStartDate: endType == RecurrenceEndType.onDate ? recurrenceEndDate : null,
              onDateChanged: (d) => setState(() {
                startDate = d;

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
            ElevatedButton(onPressed: _save, child: const Text('Salva modifiche')),
          ],
        ),
      ),
    );
  }

  void _save() {
    if (!_formKey.currentState!.validate()) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Correggi gli errori nel modulo prima di salvare')));
      return;
    }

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
        start: startDate!,
        end: recurrenceEndDate,
        weekdays: weekdays,
        dayOfMonth: dayOfMonth,
      );

      if (error != null) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error)));
        return;
      } else if (recurrenceType == RecurrenceType.daily &&
          interval == 1 &&
          isSameDay(normalize(recurrenceEndDate!), normalize(startDate!))) {
        recurrenceEndDate = null; // single occurrence
        isRecurring = false;
      }
    }

    final updatedEvent = Event(
      id: widget.eventId,
      title: _titleController.text.trim(),
      description: _descriptionController.text.isEmpty ? null : _descriptionController.text,
      date: startDate!,
      time: startTime != null ? EventTime(start: startTime!, end: endTime) : null,
      recurrence: isRecurring
          ? RecurrenceRule(
              type: recurrenceType,
              interval: interval,
              weekdays: weekdays.isEmpty ? null : weekdays,
              dayOfMonth: recurrenceType == RecurrenceType.monthly ? dayOfMonth : null,
              startDate: startDate!,
              endDate: endType == RecurrenceEndType.onDate ? recurrenceEndDate : null,
              maxOccurrences: endType == RecurrenceEndType.afterOccurrences ? maxOccurrences : null,
            )
          : null,
    );

    ref.read(eventListProvider.notifier).updateEvent(updatedEvent);

    if (!mounted) return;
    Navigator.pop(context, updatedEvent);
  }
}
