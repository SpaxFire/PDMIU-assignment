int getHashCode(DateTime key) {
  return key.day * 1000000 + key.month * 10000 + key.year;
}

// Returns true if the given weekday (1 = Monday .. 7 = Sunday) occurs between start and end.
bool weekdayInRange(int weekday, DateTime start, DateTime end) {
  if (start.isAfter(end)) return false;

  // Days until the next occurrence of the desired weekday
  int daysUntilWeekday = (weekday - start.weekday + 7) % 7;

  // The first occurrence of this weekday in the range
  final firstOccurrence = start.add(Duration(days: daysUntilWeekday));

  // If the first occurrence is on or before end, it exists in the range
  return !firstOccurrence.isAfter(end);
}

/// Returns true if the given day of month occurs between start and end
bool dayOfMonthInRange(int dayOfMonth, DateTime start, DateTime end) {
  if (start.isAfter(end)) return false;

  // Check for the first occurrence of that day in the start month
  final firstOccurrenceThisMonth = DateTime(start.year, start.month, dayOfMonth);
  if (!firstOccurrenceThisMonth.isBefore(start) && !firstOccurrenceThisMonth.isAfter(end)) {
    return true;
  }

  // Check for the next month
  final nextMonth = DateTime(start.year, start.month + 1, dayOfMonth);
  if (!nextMonth.isBefore(start) && !nextMonth.isAfter(end)) {
    return true;
  }

  // Works for ranges that span multiple months
  // General formula: there exists a month m between start.month and end.month where dayOfMonth is valid
  for (var y = start.year; y <= end.year; y++) {
    final startM = y == start.year ? start.month : 1;
    final endM = y == end.year ? end.month : 12;
    for (var m = startM; m <= endM; m++) {
      final daysInMonth = DateTime(y, m + 1, 0).day;
      if (dayOfMonth <= daysInMonth) {
        final candidate = DateTime(y, m, dayOfMonth);
        if (!candidate.isBefore(start) && !candidate.isAfter(end)) return true;
      }
    }
  }

  return false;
}

// Returns true if a specific month/day exists in the range [start, end]
bool dateInRange(int month, int day, DateTime start, DateTime end) {
  if (start.isAfter(end)) return false;

  for (var y = start.year; y <= end.year; y++) {
    final daysInMonth = DateTime(y, month + 1, 0).day;
    if (day > daysInMonth) continue; // skip invalid days (Feb 30, etc.)
    final candidate = DateTime(y, month, day);
    if (!candidate.isBefore(start) && !candidate.isAfter(end)) return true;
  }

  return false;
}
