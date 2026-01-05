import 'package:medical_calendar/models/event.dart';
import 'package:medical_calendar/models/recurrence_rule.dart';
import 'package:table_calendar/table_calendar.dart';

DateTime normalize(DateTime date) => DateTime(date.year, date.month, date.day);

bool occursOn(Event event, DateTime day) {
  final target = normalize(day);
  final eventDate = normalize(event.date);
  final rule = event.recurrence;

  // One-time event
  if (rule == null) {
    return isSameDay(eventDate, target);
  }

  // Check rule match
  if (!matchesRule(event, target)) return false;

  // Enforce max occurrences
  if (rule.maxOccurrences != null) {
    final count = countOccurrencesUpTo(event, target);
    if (count > rule.maxOccurrences!) return false;
  }

  return true;
}

bool matchesRule(Event event, DateTime day) {
  final rule = event.recurrence!;
  final start = normalize(rule.startDate ?? event.date);
  final end = rule.endDate != null ? normalize(rule.endDate!) : null;
  final target = normalize(day);

  if (target.isBefore(start)) return false;
  if (end != null && target.isAfter(end)) {
    return false;
  }

  switch (rule.type) {
    case RecurrenceType.daily:
      return daysBetween(start, target) % rule.interval == 0;

    case RecurrenceType.weekly:
      final weeks = weeksBetween(start, target);
      if (weeks % rule.interval != 0) return false;
      return rule.weekdays?.contains(target.weekday) ?? false;

    case RecurrenceType.monthly:
      final months = monthsBetween(start, target);
      if (months % rule.interval != 0) return false;

      final lastDayOfMonth = DateTime(target.year, target.month + 1, 0).day;

      final effectiveDay = rule.dayOfMonth!.clamp(1, lastDayOfMonth);

      return target.day == effectiveDay;

    case RecurrenceType.yearly:
      final years = yearsBetween(start, target);
      if (years % rule.interval != 0) return false;

      return event.date.month == target.month && event.date.day == target.day;
  }
}

int countOccurrencesUpTo(Event event, DateTime day) {
  final rule = event.recurrence!;
  final start = normalize(rule.startDate ?? event.date);
  final target = normalize(day);

  if (target.isBefore(start)) return 0;

  switch (rule.type) {
    case RecurrenceType.daily:
      return (daysBetween(start, target) ~/ rule.interval) + 1;

    case RecurrenceType.weekly:
      return countWeeklyOccurrencesUpTo(event, target);

    case RecurrenceType.monthly:
      return (monthsBetween(start, target) ~/ rule.interval) + 1;

    case RecurrenceType.yearly:
      return (yearsBetween(start, target) ~/ rule.interval) + 1;
  }
}

int countWeeklyOccurrencesUpTo(Event event, DateTime target) {
  final rule = event.recurrence!;
  final start = normalize(rule.startDate ?? event.date);

  if (target.isBefore(start)) return 0;

  final weekdays = rule.weekdays!.toList()..sort();
  int count = 0;

  DateTime cursor = start;

  while (!cursor.isAfter(target)) {
    // verifica intervallo settimanale
    final weeksDiff = weeksBetween(start, cursor);
    if (weeksDiff % rule.interval == 0 && weekdays.contains(cursor.weekday)) {
      count++;
    }

    cursor = cursor.add(const Duration(days: 1));
  }

  return count;
}

DateTime startOfWeek(DateTime date) {
  final normalized = normalize(date);
  return normalized.subtract(Duration(days: normalized.weekday - DateTime.monday));
}

int lastDayOfMonth(DateTime date) {
  final nextMonth = DateTime(date.year, date.month + 1, 1);
  return nextMonth.subtract(const Duration(days: 1)).day;
}

int daysBetween(DateTime from, DateTime to) {
  return to.difference(from).inDays;
}

int weeksBetween(DateTime from, DateTime to) {
  final fromWeek = startOfWeek(from);
  final toWeek = startOfWeek(to);
  return toWeek.difference(fromWeek).inDays ~/ 7;
}

int monthsBetween(DateTime from, DateTime to) {
  return (to.year - from.year) * 12 + (to.month - from.month);
}

int yearsBetween(DateTime from, DateTime to) {
  return to.year - from.year;
}
