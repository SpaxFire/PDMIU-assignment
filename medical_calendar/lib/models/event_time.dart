import 'package:flutter/material.dart';

class EventTime {
  /// Start time of the event
  final TimeOfDay start;

  /// Optional end time
  /// null = instantaneous event
  final TimeOfDay? end;

  const EventTime({required this.start, this.end});

  bool get isInstant => end == null;

  static EventTime fromJson(Map<String, dynamic> json) {
    return EventTime(
      start: TimeOfDay(hour: json['startHour'], minute: json['startMinute']),
      end: json['endHour'] != null ? TimeOfDay(hour: json['endHour'], minute: json['endMinute']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'startHour': start.hour,
      'startMinute': start.minute,
      'endHour': end?.hour,
      'endMinute': end?.minute,
    };
  }
}
