import 'recurrence_rule.dart';
import 'event_time.dart';

// The Event class represents a calendar event (aka a specific medicine)
// with a base date specifying when it should be taken,
// with an optional recurrence rule (every week, every month, the 15th of each month, etc.)
class Event {
  final String id;
  final String title;
  final String? description;

  // Calendar date of the event
  final DateTime date;

  // Optional time window of the event
  final EventTime? time;

  // Optional recurrence rule of the event
  final RecurrenceRule? recurrence;

  const Event({
    required this.id,
    required this.title,
    this.description,
    required this.date,
    this.time,
    this.recurrence,
  });

  bool isAllDay() {
    return time == null;
  }

  bool isRecurrent() {
    return recurrence != null;
  }

  bool hasIntervalRecurrence() {
    return isRecurrent() && recurrence!.interval > 1;
  }

  bool hasEndDate() {
    return isRecurrent() && recurrence!.endDate != null;
  }

  bool hasMaxOccurrences() {
    return isRecurrent() && recurrence!.maxOccurrences != null;
  }

  static Event fromJson(Map<String, dynamic> json) {
    return Event(
      id: json['id'] as String,
      title: json['title'] as String? ?? "",
      description: json['description'] as String?,
      date: DateTime.parse(json['date'] as String),
      time: json['time'] != null ? EventTime.fromJson(json['time']) : null,
      recurrence: json['recurrence'] != null ? RecurrenceRule.fromJson(json['recurrence']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'date': date.toIso8601String(),
      'time': time?.toJson(),
      'recurrence': recurrence?.toJson(),
    };
  }
}
