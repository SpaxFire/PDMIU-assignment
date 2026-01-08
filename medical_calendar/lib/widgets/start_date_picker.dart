import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class StartDatePicker extends StatelessWidget {
  final DateTime startDate;
  final ValueChanged<DateTime> onDateChanged;
  final DateTime? maxStartDate;

  const StartDatePicker({
    super.key,
    required this.startDate,
    required this.onDateChanged,
    this.maxStartDate,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: const Text('Data inizio'),
      subtitle: Text(DateFormat.yMMMd('it_IT').format(startDate)),
      onTap: () async {
        final picked = await showDatePicker(
          context: context,
          initialDate: startDate,
          firstDate: DateTime(2000),
          lastDate: maxStartDate ?? DateTime(2100),
        );

        if (picked != null) {
          // Optional: auto-adjust end date if needed
          onDateChanged(picked);
        }
      },
    );
  }
}
