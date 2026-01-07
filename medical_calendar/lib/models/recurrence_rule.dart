enum RecurrenceType { daily, weekly, monthly, yearly }

class RecurrenceRule {
  final RecurrenceType type;

  /// Every N units (1 = every, 2 = every 2, etc.)
  final int interval;

  /// For weekly recurrence
  final Set<int>? weekdays;

  /// For monthly recurrence
  final int? dayOfMonth;

  /// Recurrence window
  final DateTime? startDate;
  final DateTime? endDate;
  final int? maxOccurrences;

  const RecurrenceRule({
    required this.type,
    this.interval = 1,
    this.weekdays,
    this.dayOfMonth,
    this.startDate,
    this.endDate,
    this.maxOccurrences,
  });

  static RecurrenceRule fromJson(Map<String, dynamic> json) {
    return RecurrenceRule(
      type: RecurrenceType.values.firstWhere((e) => e.toString() == 'RecurrenceType.${json['type']}'),
      interval: json['interval'] ?? 1,
      weekdays: json['weekdays'] != null ? Set<int>.from(json['weekdays']) : null,
      dayOfMonth: json['dayOfMonth'],
      startDate: json['startDate'] != null ? DateTime.parse(json['startDate']) : null,
      endDate: json['endDate'] != null ? DateTime.parse(json['endDate']) : null,
      maxOccurrences: json['maxOccurrences'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'type': type.toString().split('.').last,
      'interval': interval,
      'weekdays': weekdays?.toList(),
      'dayOfMonth': dayOfMonth,
      'startDate': startDate?.toIso8601String(),
      'endDate': endDate?.toIso8601String(),
      'maxOccurrences': maxOccurrences,
    };
  }
}
