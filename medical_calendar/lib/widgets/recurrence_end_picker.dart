import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

enum RecurrenceEndType { never, onDate, afterOccurrences }

class RecurrenceEndPicker extends StatelessWidget {
  const RecurrenceEndPicker({
    super.key,
    required this.endType,
    required this.onEndTypeChanged,
    this.recurrenceEndDate,
    this.maxOccurrences,
    this.startDate,
    this.onDateChanged,
    this.onOccurrencesChanged,
  });

  final RecurrenceEndType endType;
  final ValueChanged<RecurrenceEndType> onEndTypeChanged;

  final DateTime? recurrenceEndDate;
  final int? maxOccurrences;
  final DateTime? startDate;

  final ValueChanged<DateTime>? onDateChanged;
  final ValueChanged<int>? onOccurrencesChanged;

  // adjust font size based on platform (to decide later if needed)
  final double fontSize = kIsWeb ? 16 : 16;

  @override
  Widget build(BuildContext context) {
    return InputDecorator(
      decoration: InputDecoration(
        labelText: 'Fine',
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          RadioListTile<RecurrenceEndType>(
            visualDensity: const VisualDensity(
              horizontal: -4, // reduce horizontal space around radio
            ),
            contentPadding: EdgeInsets.zero,
            title: Text('Mai', style: TextStyle(fontSize: fontSize)),
            value: RecurrenceEndType.never,
            groupValue: endType,
            onChanged: (v) => v != null ? onEndTypeChanged(v) : null,
          ),
          RadioListTile<RecurrenceEndType>(
            visualDensity: const VisualDensity(
              horizontal: -4, // reduce horizontal space around radio
            ),
            contentPadding: EdgeInsets.zero,
            title: Row(
              children: [
                Text('Data', style: TextStyle(fontSize: fontSize)),
                const SizedBox(width: 12),
                _inlineDateField(context),
              ],
            ),
            value: RecurrenceEndType.onDate,
            groupValue: endType,
            onChanged: (v) => v != null ? onEndTypeChanged(v) : null,
          ),
          RadioListTile<RecurrenceEndType>(
            visualDensity: const VisualDensity(
              horizontal: -4, // reduce horizontal space around radio
            ),
            contentPadding: EdgeInsets.zero,
            title: Wrap(children: [Flexible(child: _inlineOccurrencesStepper())]),
            value: RecurrenceEndType.afterOccurrences,
            groupValue: endType,
            onChanged: (v) => v != null ? onEndTypeChanged(v) : null,
          ),
        ],
      ),
    );
  }

  Widget _inlineDateField(BuildContext context) {
    final enabled = endType == RecurrenceEndType.onDate;
    final date = recurrenceEndDate ?? (startDate ?? DateTime.now());

    return IgnorePointer(
      ignoring: !enabled,
      child: Opacity(
        opacity: enabled ? 1 : 0.4,
        child: InkWell(
          onTap: () async {
            final picked = await showDatePicker(
              context: context,
              initialDate: date,
              firstDate: startDate ?? DateTime(2000), // prevent selecting before startDate
              lastDate: DateTime(2100),
            );
            if (picked != null && onDateChanged != null) {
              onDateChanged!(picked);
            }
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Text(
              DateFormat.yMMMd('it_IT').format(date),
              style: TextStyle(fontSize: fontSize, fontWeight: FontWeight.w500),
            ),
          ),
        ),
      ),
    );
  }

  Widget _inlineOccurrencesStepper() {
    final enabled = endType == RecurrenceEndType.afterOccurrences;
    final current = maxOccurrences ?? 1;

    return IgnorePointer(
      ignoring: !enabled,
      child: Opacity(
        opacity: enabled ? 1 : 0.4,
        child: Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 4,
          children: [
            Text('Dopo', style: TextStyle(fontSize: fontSize)),
            IconButton(
              icon: const Icon(Icons.remove),
              onPressed: enabled && current > 1 ? () => onOccurrencesChanged?.call(current - 1) : null,
            ),
            SizedBox(
              width: 40,
              child: Center(
                child: Text(
                  '$current',
                  style: TextStyle(fontSize: fontSize, fontWeight: FontWeight.w500),
                ),
              ),
            ),
            IconButton(
              icon: const Icon(Icons.add),
              onPressed: enabled ? () => onOccurrencesChanged?.call(current + 1) : null,
            ),
            Text(current == 1 ? 'occorrenza' : 'occorrenze', style: TextStyle(fontSize: fontSize)),
          ],
        ),
      ),
    );
  }
}
