import 'package:medical_calendar/models/event.dart';
import 'package:medical_calendar/models/recurrence_rule.dart';
import 'package:table_calendar/table_calendar.dart';

DateTime normalize(DateTime date) => DateTime(date.year, date.month, date.day);

bool occursOn(Event event, DateTime day) {
  final targetDay = normalize(day);
  final eventDate = normalize(event.date);

  final rule = event.recurrence;

  // One-time event
  if (rule == null || rule.type == RecurrenceType.none) {
    return isSameDay(eventDate, targetDay);
  }

  // Normalize recurrence bounds
  final start = normalize(rule.startDate ?? event.date);
  final end = rule.endDate != null ? normalize(rule.endDate!) : null;

  // Outside recurrence window
  if (targetDay.isBefore(start)) return false;
  if (end != null && targetDay.isAfter(end)) return false;

  switch (rule.type) {
    case RecurrenceType.weekly:
      return rule.weekdays?.contains(targetDay.weekday) ?? false;

    case RecurrenceType.monthly:
      return rule.dayOfMonth == targetDay.day;

    case RecurrenceType.none:
      return isSameDay(eventDate, targetDay);
  }
}
