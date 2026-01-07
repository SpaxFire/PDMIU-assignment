import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:medical_calendar/utils/formatting.dart';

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

  @override
  Widget build(BuildContext context) {
    final isEndDateBeforeStart =
        recurrenceEndDate != null &&
        startDate != null &&
        normalize(recurrenceEndDate!).isBefore(normalize(startDate!));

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
            title: const Text('Mai'),
            value: RecurrenceEndType.never,
            groupValue: endType,
            onChanged: (v) => v != null ? onEndTypeChanged(v) : null,
          ),
          RadioListTile<RecurrenceEndType>(
            visualDensity: const VisualDensity(
              horizontal: -4, // reduce horizontal space around radio
            ),
            contentPadding: EdgeInsets.zero,
            title: Flexible(
              child: Row(
                children: [
                  const Text('Data'),
                  const SizedBox(width: 12),
                  _inlineDateField(context),
                  if (isEndDateBeforeStart)
                    Padding(
                      padding: const EdgeInsets.only(top: 4.0),
                      child: Text(
                        'La data di fine non può essere prima della data di inizio.',
                        style: TextStyle(color: Theme.of(context).colorScheme.error, fontSize: 12),
                      ),
                    ),
                ],
              ),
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
            title: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Dopo'),
                Flexible(child: _inlineOccurrencesStepper()),
              ],
            ),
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
              DateFormat('d MMM y').format(date),
              style: const TextStyle(fontWeight: FontWeight.w500),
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
        child: Row(
          children: [
            IconButton(
              icon: const Icon(Icons.remove),
              onPressed: enabled && current > 1 ? () => onOccurrencesChanged?.call(current - 1) : null,
            ),
            SizedBox(
              width: 10,
              child: Center(
                child: Text(
                  '$current',
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                ),
              ),
            ),
            IconButton(
              icon: const Icon(Icons.add),
              onPressed: enabled ? () => onOccurrencesChanged?.call(current + 1) : null,
            ),
            Text(current == 1 ? 'occorrenza' : 'occorrenze'),
          ],
        ),
      ),
    );
  }
}
