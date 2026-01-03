enum RecurrenceType { none, weekly, monthly }

class RecurrenceRule {
  final RecurrenceType type;
  final Set<int>? weekdays;
  final int? dayOfMonth;
  final DateTime? startDate;
  final DateTime? endDate;

  const RecurrenceRule({
    required this.type,
    this.weekdays,
    this.dayOfMonth,
    this.startDate,
    this.endDate,
  });

  static RecurrenceRule fromJson(Map<String, dynamic> json) {
    return RecurrenceRule(
      type: RecurrenceType.values.firstWhere((e) => e.toString() == 'RecurrenceType.${json['type']}'),
      weekdays: json['weekdays'] != null ? Set<int>.from(json['weekdays']) : null,
      dayOfMonth: json['dayOfMonth'],
      startDate: json['startDate'] != null ? DateTime.parse(json['startDate']) : null,
      endDate: json['endDate'] != null ? DateTime.parse(json['endDate']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'type': type.toString().split('.').last,
      'weekdays': weekdays?.toList(),
      'dayOfMonth': dayOfMonth,
      'startDate': startDate?.toIso8601String(),
      'endDate': endDate?.toIso8601String(),
    };
  }
}
