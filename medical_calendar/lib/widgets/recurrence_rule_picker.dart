import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:medical_calendar/models/recurrence_rule.dart';
import 'package:medical_calendar/utils/formatting.dart';
import 'package:medical_calendar/widgets/weekly_picker.dart';

typedef IntervalChanged = void Function(int);
typedef RecurrenceTypeChanged = void Function(RecurrenceType);
typedef DayOfMonthChanged = void Function(int?);
typedef WeekdaysChanged = void Function(Set<int>);

class RecurrenceRulePicker extends StatefulWidget {
  const RecurrenceRulePicker({
    super.key,
    required this.interval,
    required this.recurrenceType,
    required this.onIntervalChanged,
    required this.onRecurrenceTypeChanged,
    this.dayOfMonth,
    this.onDayOfMonthChanged,
    this.weekdays,
    this.onWeekdaysChanged,
  });

  final int interval;
  final RecurrenceType recurrenceType;
  final IntervalChanged onIntervalChanged;
  final RecurrenceTypeChanged onRecurrenceTypeChanged;

  final int? dayOfMonth;
  final DayOfMonthChanged? onDayOfMonthChanged;

  final Set<int>? weekdays;
  final WeekdaysChanged? onWeekdaysChanged;

  @override
  State<RecurrenceRulePicker> createState() => _RecurrenceRulePickerState();
}

class _RecurrenceRulePickerState extends State<RecurrenceRulePicker> {
  late final TextEditingController _intervalController;
  late final TextEditingController _dayOfMonthController;
  late int _lastValidInterval;
  late int _lastValidDayOfMonth;

  final FocusNode _intervalFocus = FocusNode();
  final FocusNode _dayOfMonthFocus = FocusNode();

  @override
  void initState() {
    super.initState();
    _lastValidInterval = widget.interval;
    _intervalController = TextEditingController(text: widget.interval.toString());

    _lastValidDayOfMonth = widget.dayOfMonth ?? 1;
    _dayOfMonthController = TextEditingController(
      text: widget.dayOfMonth?.toString() ?? _lastValidDayOfMonth.toString(),
    );
  }

  @override
  void dispose() {
    _intervalController.dispose();
    _dayOfMonthController.dispose();
    _intervalFocus.dispose();
    _dayOfMonthFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return InputDecorator(
      decoration: const InputDecoration(labelText: 'Tipo di ricorrenza', border: OutlineInputBorder()),
      child: Padding(
        padding: const EdgeInsets.all(4.0),
        child: Wrap(
          spacing: 10,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            const Text('Si ripete ogni', style: TextStyle(fontSize: 16)),
            SizedBox(
              width: 60,
              child: Focus(
                focusNode: _intervalFocus,
                onFocusChange: (hasFocus) {
                  if (!hasFocus && int.tryParse(_intervalController.text) == null) {
                    _intervalController.text = _lastValidInterval.toString();
                    widget.onIntervalChanged(_lastValidInterval);
                  }
                },
                child: TextFormField(
                  controller: _intervalController,
                  textAlign: TextAlign.center,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: const InputDecoration(isDense: true, border: OutlineInputBorder()),
                  onChanged: (v) {
                    final value = int.tryParse(v);
                    if (value != null && value > 0) {
                      _lastValidInterval = value;
                      widget.onIntervalChanged(value);
                    } else {
                      widget.onIntervalChanged(_lastValidInterval);
                    }
                  },
                ),
              ),
            ),

            // Recurrence type dropdown
            SizedBox(
              width: 110,
              child: DropdownButtonHideUnderline(
                child: DropdownButton<RecurrenceType>(
                  isExpanded: true,
                  value: widget.recurrenceType,
                  items: RecurrenceType.values.map((type) {
                    return DropdownMenuItem(
                      value: type,
                      child: Center(
                        child: Text(recurrenceUnit(type, widget.interval), textAlign: TextAlign.center),
                      ),
                    );
                  }).toList(),
                  onChanged: (v) {
                    if (v != null) widget.onRecurrenceTypeChanged(v);
                  },
                ),
              ),
            ),

            // Monthly "day of month" field
            if (widget.recurrenceType == RecurrenceType.monthly) ...[
              const Text('il giorno'),
              SizedBox(
                width: 60,
                child: Focus(
                  focusNode: _dayOfMonthFocus,
                  onFocusChange: (hasFocus) {
                    if (!hasFocus) {
                      final value = int.tryParse(_dayOfMonthController.text);
                      if (value == null) {
                        _dayOfMonthController.text = _lastValidDayOfMonth.toString();
                        widget.onDayOfMonthChanged?.call(_lastValidDayOfMonth);
                      } else if (value < 1 || value > 31) {
                        final clamped = value.clamp(1, 31);
                        _dayOfMonthController.text = clamped.toString();
                        _lastValidDayOfMonth = clamped;
                        widget.onDayOfMonthChanged?.call(clamped);
                      }
                    }
                  },
                  child: TextFormField(
                    controller: _dayOfMonthController,
                    textAlign: TextAlign.center,
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(2),
                    ],
                    decoration: const InputDecoration(isDense: true, border: OutlineInputBorder()),
                    onChanged: (v) {
                      final value = int.tryParse(v);
                      if (value != null && value >= 1 && value <= 31) {
                        _lastValidDayOfMonth = value;
                        widget.onDayOfMonthChanged?.call(value);
                      } else {
                        widget.onDayOfMonthChanged?.call(null);
                      }
                    },
                  ),
                ),
              ),
            ],

            if (widget.recurrenceType == RecurrenceType.weekly &&
                widget.weekdays != null &&
                widget.onWeekdaysChanged != null) ...[
              const SizedBox(height: 12),
              WeeklyPickerFormField(
                selectedDays: widget.weekdays!,
                onChanged: widget.onWeekdaysChanged!,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
