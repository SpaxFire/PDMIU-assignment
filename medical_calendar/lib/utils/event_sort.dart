import 'package:medical_calendar/models/event.dart';

int compareEventsByTime(Event a, Event b) {
  final aTime = a.time;
  final bTime = b.time;

  // 1. All-day events first
  if (aTime == null && bTime == null) return 0;
  if (aTime == null) return -1;
  if (bTime == null) return 1;

  // 2. Both timed → compare start times
  final aMinutes = aTime.start.hour * 60 + aTime.start.minute;
  final bMinutes = bTime.start.hour * 60 + bTime.start.minute;

  final cmp = aMinutes.compareTo(bMinutes);
  if (cmp != 0) return cmp;

  // 3. Stable fallback (title or id)
  return a.title.compareTo(b.title);
}
