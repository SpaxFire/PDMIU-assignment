import 'package:flutter/material.dart';
import 'package:medical_calendar/models/event.dart';
import 'package:medical_calendar/models/recurrence_rule.dart';
import 'package:table_calendar/table_calendar.dart';

Map<CalendarFormat, String> calendarFormats(BuildContext context) {
  return {
    CalendarFormat.month: 'Mese',
    CalendarFormat.twoWeeks: '2 settimane',
    CalendarFormat.week: '1 settimana',
  };
}

extension StringCapitalization on String {
  String capitalize() {
    if (isEmpty) return this;
    return this[0].toUpperCase() + substring(1);
  }
}

const Map<int, String> _italianWeekdays = {
  DateTime.monday: 'lunedì',
  DateTime.tuesday: 'martedì',
  DateTime.wednesday: 'mercoledì',
  DateTime.thursday: 'giovedì',
  DateTime.friday: 'venerdì',
  DateTime.saturday: 'sabato',
  DateTime.sunday: 'domenica',
};

String formatEventTime(BuildContext context, Event event) {
  final time = event.time;
  if (time == null) return 'Tutto il giorno';

  final localizations = MaterialLocalizations.of(context);

  // to garantee 24-hour format
  String format(TimeOfDay t) => localizations.formatTimeOfDay(t, alwaysUse24HourFormat: true);

  final start = format(time.start);

  if (time.end == null) {
    return start;
  }

  final end = format(time.end!);
  return '$start - $end';
}

String formatWeekdays(Set<int> weekdays) {
  final names = (weekdays.toList()..sort()).map((d) => _italianWeekdays[d]!).toList();

  switch (names.length) {
    case 0:
      return '';
    case 1:
      return names.first;
    case 2:
      return '${names.first} e ${names.last}';
    case 7:
      return 'tutti i giorni';
    default:
      return '${names.sublist(0, names.length - 1).join(', ')} e ${names.last}';
  }
}

String recurrenceLabel(Event event) {
  switch (event.recurrence?.type) {
    case RecurrenceType.daily:
      if (event.hasIntervalRecurrence()) {
        return 'Ogni ${event.recurrence!.interval} giorni';
      }
      return 'Giornaliero';
    case RecurrenceType.weekly:
      if (event.hasIntervalRecurrence()) {
        return 'Ogni ${event.recurrence!.interval} settimane';
      }
      return 'Settimanale';
    case RecurrenceType.monthly:
      if (event.hasIntervalRecurrence()) {
        return 'Ogni ${event.recurrence!.interval} mesi';
      }
      return 'Mensile';
    case RecurrenceType.yearly:
      if (event.hasIntervalRecurrence()) {
        return 'Ogni ${event.recurrence!.interval} anni';
      }
      return 'Annuale';
    case null:
      return '';
  }
}

String detailedRecurrenceLabel(Event event) {
  String label = '';
  switch (event.recurrence?.type) {
    case RecurrenceType.daily:
      if (event.hasIntervalRecurrence()) {
        return 'Ogni ${event.recurrence!.interval} giorni';
      }
      return 'Ogni giorno';
    case RecurrenceType.weekly:
      final rule = event.recurrence!;
      final days = rule.weekdays != null && rule.weekdays!.isNotEmpty
          ? formatWeekdays(rule.weekdays!)
          : '';

      if (event.hasIntervalRecurrence()) {
        label = 'Ogni ${rule.interval} settimane il $days';
      } else {
        label = 'Ogni settimana il $days';
      }
      return label;
    case RecurrenceType.monthly:
      if (event.hasIntervalRecurrence()) {
        return 'Ogni ${event.recurrence!.interval} mesi il giorno ${event.recurrence!.dayOfMonth}';
      }
      return 'Ogni mese il giorno ${event.recurrence!.dayOfMonth}';
    case RecurrenceType.yearly:
      if (event.hasIntervalRecurrence()) {
        return 'Ogni ${event.recurrence!.interval} anni';
      }
      return 'Ogni anno';
    case null:
      return '';
  }
}

String recurrenceUnit(RecurrenceType type, int interval) {
  final isSingular = interval == 1;

  switch (type) {
    case RecurrenceType.daily:
      return isSingular ? 'giorno' : 'giorni';
    case RecurrenceType.weekly:
      return isSingular ? 'settimana' : 'settimane';
    case RecurrenceType.monthly:
      return isSingular ? 'mese' : 'mesi';
    case RecurrenceType.yearly:
      return isSingular ? 'anno' : 'anni';
  }
}

DateTime normalize(DateTime date) => DateTime(date.year, date.month, date.day);
