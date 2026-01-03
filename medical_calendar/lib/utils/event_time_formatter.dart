import 'package:flutter/material.dart';
import 'package:medical_calendar/models/event.dart';

String formatEventTime(BuildContext context, Event event) {
  final time = event.time;
  if (time == null) return 'All day';

  final start = time.start.format(context);
  if (time.end == null) return start;

  return '$start - ${time.end!.format(context)}';
}
