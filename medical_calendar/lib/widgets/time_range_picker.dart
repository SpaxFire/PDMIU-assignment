import 'package:flutter/material.dart';
import 'package:medical_calendar/widgets/time_tile.dart';

class TimeRangePicker extends StatelessWidget {
  final TimeOfDay? startTime;
  final TimeOfDay? endTime;
  final ValueChanged<TimeOfDay?> onStartChanged;
  final ValueChanged<TimeOfDay?> onEndChanged;

  const TimeRangePicker({
    super.key,
    this.startTime,
    this.endTime,
    required this.onStartChanged,
    required this.onEndChanged,
  });

  @override
  Widget build(BuildContext context) {
    final hasStartTime = startTime != null; // Enable end time only if start time is set

    return Column(
      children: [
        TimeTile(label: 'Orario inizio', time: startTime, onPick: onStartChanged),
        TimeTile(
          label: 'Orario fine (opzionale)',
          time: endTime,
          enabled: hasStartTime,
          onPick: onEndChanged,
        ),
      ],
    );
  }
}
