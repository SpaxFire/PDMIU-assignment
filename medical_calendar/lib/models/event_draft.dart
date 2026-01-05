import 'package:flutter/material.dart';
import 'package:medical_calendar/models/recurrence_rule.dart';

class EventDraft {
  String title = '';
  String? description;

  DateTime date = DateTime.now();
  TimeOfDay? startTime;
  TimeOfDay? endTime;

  bool allDay = true;

  RecurrenceType? recurrenceType;
  int interval = 1;
  Set<int> weekdays = {};
  int? dayOfMonth;
  DateTime? recurrenceEndDate;
  int? maxOccurrences;
}
