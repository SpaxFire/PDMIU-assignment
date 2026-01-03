import 'recurrence_rule.dart';

// The Event class represents a calendar event (aka a specific medicine)
// with a base date specifying when it should be taken,
// with an optional recurrence rule (every week, every month, the 15th of each month, etc.)
class Event {
  final String id;
  final String title;
  final String? description;

  // The base date of the event
  final DateTime date;

  // The recurrence rule of the event (if any)
  final RecurrenceRule? recurrence;

  const Event({
    required this.id,
    required this.title,
    this.description,
    required this.date,
    this.recurrence,
  });

  static Event fromJson(Map<String, dynamic> json) {
    return Event(
      id: (json['id'] as int).toString(),
      title: json['title'] as String? ?? "",
      description: json['description'] as String? ?? "",
      date: DateTime.parse(json['date'] as String),
      recurrence: json['recurrence'] != null ? RecurrenceRule.fromJson(json['recurrence']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'date': date.toIso8601String(),
      'recurrence': recurrence?.toJson(),
    };
  }
}
