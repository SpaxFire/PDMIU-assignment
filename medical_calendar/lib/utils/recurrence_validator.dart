import 'package:medical_calendar/models/recurrence_rule.dart';
import 'package:medical_calendar/utils/formatting.dart';

/// Returns `null` if the recurrence configuration is valid,
/// otherwise returns a localized error message.
String? validateRecurrence({
  required RecurrenceType type,
  required DateTime start,
  required DateTime? end,
  required Set<int> weekdays,
  int? dayOfMonth,
}) {
  start = normalize(start);
  end = normalize(end!);

  if (start.isAfter(end)) {
    return 'La data di fine non può precedere la data di inizio.';
  }

  switch (type) {
    case RecurrenceType.daily:
      // Always valid if start <= end
      return null;

    case RecurrenceType.weekly:
      if (weekdays.isEmpty) {
        return 'Seleziona almeno un giorno della settimana.';
      }

      final hasAny = weekdays.any((w) => _weekdayInRange(w, start, end!));

      if (!hasAny) {
        return 'Nessun giorno selezionato cade tra il ${formatDate(start)} e il ${formatDate(end)}.';
      }
      return null;

    case RecurrenceType.monthly:
      if (dayOfMonth == null) {
        return 'Seleziona un giorno del mese.';
      }

      if (!_dayOfMonthInRange(dayOfMonth, start, end)) {
        return 'Il giorno del mese selezionato non cade nel periodo tra il ${formatDate(start)} e il ${formatDate(end)}.';
      }
      return null;

    case RecurrenceType.yearly:
      if (!_dateInRange(start.month, start.day, start, end)) {
        return 'La data annuale non cade nel periodo tra il ${formatDate(start)} e il ${formatDate(end)}.';
      }
      return null;
  }
}

String formatDate(DateTime start) {
  return '${start.day}/${start.month}/${start.year}';
}

bool _weekdayInRange(int weekday, DateTime start, DateTime end) {
  final offset = (weekday - start.weekday + 7) % 7;
  final first = start.add(Duration(days: offset));
  return !first.isAfter(end);
}

bool _dayOfMonthInRange(int dayOfMonth, DateTime start, DateTime end) {
  for (var y = start.year; y <= end.year; y++) {
    final startM = y == start.year ? start.month : 1;
    final endM = y == end.year ? end.month : 12;

    for (var m = startM; m <= endM; m++) {
      final daysInMonth = DateTime(y, m + 1, 0).day;
      if (dayOfMonth <= daysInMonth) {
        final d = DateTime(y, m, dayOfMonth);
        if (!d.isBefore(start) && !d.isAfter(end)) {
          return true;
        }
      }
    }
  }
  return false;
}

bool _dateInRange(int month, int day, DateTime start, DateTime end) {
  for (var y = start.year; y <= end.year; y++) {
    final daysInMonth = DateTime(y, month + 1, 0).day;
    if (day > daysInMonth) continue;

    final d = DateTime(y, month, day);
    if (!d.isBefore(start) && !d.isAfter(end)) {
      return true;
    }
  }
  return false;
}
