import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:medical_calendar/models/event.dart';
import 'package:medical_calendar/models/event_time.dart';
import 'package:medical_calendar/models/recurrence_rule.dart';

enum RecurrenceEndType { never, onDate, afterOccurrences }

class CreateEventPage extends StatefulWidget {
  const CreateEventPage({super.key});

  @override
  State<CreateEventPage> createState() => _CreateEventPageState();
}

class _CreateEventPageState extends State<CreateEventPage> {
  final _formKey = GlobalKey<FormState>();

  // Basic info
  String title = '';
  String? description;

  DateTime startDate = DateTime.now();
  DateTime? endDate;

  TimeOfDay? startTime;
  TimeOfDay? endTime;

  // Recurrence
  bool isRecurring = false;
  RecurrenceType recurrenceType = RecurrenceType.daily;
  int interval = 1;

  Set<int> weekdays = {};
  int? dayOfMonth;

  RecurrenceEndType endType = RecurrenceEndType.never;
  DateTime? recurrenceEndDate;
  int? maxOccurrences;

  // ─────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Crea un evento')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _titleField(),
            _descriptionField(),
            const SizedBox(height: 16),
            const Divider(),

            _datePickers(),
            _timePickers(),

            const Divider(),
            _recurrenceToggle(),
            const SizedBox(height: 12),

            if (isRecurring) ...[
              _recurrenceRuleField(),
              const SizedBox(height: 12),
              if (recurrenceType == RecurrenceType.weekly) _weekdayPicker(),
              if (recurrenceType == RecurrenceType.monthly) _dayOfMonthPicker(),

              const Divider(),
              _recurrenceEndPicker(),
            ],

            const SizedBox(height: 24),
            _saveButton(),
          ],
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────
  // FIELDS
  // ─────────────────────────────────────────────

  Widget _titleField() {
    return TextFormField(
      decoration: const InputDecoration(labelText: 'Titolo'),
      validator: (v) => v == null || v.isEmpty ? 'Richiesto' : null,
      onSaved: (v) => title = v!,
    );
  }

  Widget _descriptionField() {
    return TextFormField(
      decoration: const InputDecoration(labelText: 'Descrizione', alignLabelWithHint: true),
      onSaved: (v) => description = v,
      maxLines: 5,
    );
  }

  Widget _datePickers() {
    return Column(
      children: [
        _dateTile(label: 'Data inizio', date: startDate, onPick: (d) => setState(() => startDate = d)),
        _dateTile(
          label: 'Data fine (opzionale)',
          date: endDate,
          onPick: (d) => setState(() => endDate = d),
        ),
      ],
    );
  }

  Widget _timePickers() {
    return Column(
      children: [
        _timeTile(label: 'Dalle', time: startTime, onPick: (t) => setState(() => startTime = t)),
        _timeTile(label: 'Alle', time: endTime, onPick: (t) => setState(() => endTime = t)),
      ],
    );
  }

  Widget _recurrenceToggle() {
    return SwitchListTile(
      title: const Text('Ricorrente'),
      value: isRecurring,
      onChanged: (v) => setState(() => isRecurring = v),
    );
  }

  Widget _recurrenceRuleField() {
    return InputDecorator(
      decoration: const InputDecoration(labelText: 'Tipo di ricorrenza', border: OutlineInputBorder()),
      child: Row(
        children: [
          const Text('Si ripete ogni'),
          const SizedBox(width: 12),

          // INTERVALLO
          SizedBox(
            width: 60,
            child: TextFormField(
              textAlign: TextAlign.center,
              initialValue: interval.toString(),
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: const InputDecoration(
                isDense: true,
                border: OutlineInputBorder(),
                contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 8),
              ),
              onChanged: (v) {
                final value = int.tryParse(v);
                if (value != null && value > 0) {
                  setState(() => interval = value);
                }
              },
              onEditingComplete: () {
                if (interval < 1) setState(() => interval = 1);
              },
            ),
          ),

          const SizedBox(width: 12),

          // UNITÀ
          DropdownButtonHideUnderline(
            child: DropdownButton<RecurrenceType>(
              value: recurrenceType,
              items: RecurrenceType.values.map((type) {
                return DropdownMenuItem(value: type, child: Text(recurrenceUnit(type, interval)));
              }).toList(),
              onChanged: (v) => setState(() => recurrenceType = v!),
            ),
          ),
        ],
      ),
    );
  }

  Widget _weekdayPicker() {
    const labels = ['Lun', 'Mar', 'Mer', 'Gio', 'Ven', 'Sab', 'Dom'];

    return Wrap(
      spacing: 8,
      children: List.generate(7, (i) {
        final day = i + 1;
        return FilterChip(
          label: Text(labels[i]),
          selected: weekdays.contains(day),
          onSelected: (v) {
            setState(() {
              v ? weekdays.add(day) : weekdays.remove(day);
            });
          },
        );
      }),
    );
  }

  Widget _dayOfMonthPicker() {
    return TextFormField(
      decoration: const InputDecoration(labelText: 'Day of month'),
      keyboardType: TextInputType.number,
      onChanged: (v) => dayOfMonth = int.tryParse(v),
    );
  }

  Widget _recurrenceEndPicker() {
    return InputDecorator(
      decoration: const InputDecoration(labelText: 'Fine', border: OutlineInputBorder()),
      child: Column(
        children: [
          // MAI
          RadioListTile<RecurrenceEndType>(
            contentPadding: EdgeInsets.zero,
            title: const Text('Mai'),
            value: RecurrenceEndType.never,
            groupValue: endType,
            onChanged: (v) => setState(() => endType = v!),
          ),

          // DATA
          RadioListTile<RecurrenceEndType>(
            contentPadding: EdgeInsets.zero,
            title: Row(
              children: [
                const Text('Data'),
                const SizedBox(width: 12),
                _inlineDateField(
                  enabled: endType == RecurrenceEndType.onDate,
                  date: recurrenceEndDate ?? startDate,
                  onPick: (d) => setState(() => recurrenceEndDate = d),
                ),
              ],
            ),
            value: RecurrenceEndType.onDate,
            groupValue: endType,
            onChanged: (v) => setState(() {
              endType = v!;
              recurrenceEndDate ??= startDate;
            }),
          ),

          // DOPO
          RadioListTile<RecurrenceEndType>(
            contentPadding: EdgeInsets.zero,
            title: Row(
              children: [const Text('Dopo'), const SizedBox(width: 12), _inlineOccurrencesField()],
            ),
            value: RecurrenceEndType.afterOccurrences,
            groupValue: endType,
            onChanged: (v) => setState(() {
              endType = v!;
              maxOccurrences ??= 1;
            }),
          ),
        ],
      ),
    );
  }

  Widget _inlineDateField({
    required bool enabled,
    required DateTime date,
    required ValueChanged<DateTime> onPick,
  }) {
    return IgnorePointer(
      ignoring: !enabled,
      child: Opacity(
        opacity: enabled ? 1 : 0.4,
        child: InkWell(
          onTap: () async {
            final picked = await showDatePicker(
              context: context,
              initialDate: date,
              firstDate: DateTime(2000),
              lastDate: DateTime(2100),
            );
            if (picked != null) onPick(picked);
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

  Widget _inlineOccurrencesField() {
    final enabled = endType == RecurrenceEndType.afterOccurrences;

    return IgnorePointer(
      ignoring: !enabled,
      child: Opacity(
        opacity: enabled ? 1 : 0.4,
        child: Row(
          children: [
            SizedBox(
              width: 60,
              child: TextFormField(
                initialValue: (maxOccurrences ?? 1).toString(),
                textAlign: TextAlign.center,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: const InputDecoration(
                  isDense: true,
                  border: OutlineInputBorder(),
                  contentPadding: EdgeInsets.symmetric(vertical: 8),
                ),
                onChanged: (v) {
                  final value = int.tryParse(v);
                  if (value != null && value > 0) {
                    setState(() => maxOccurrences = value);
                  }
                },
              ),
            ),
            const SizedBox(width: 8),
            Text((maxOccurrences ?? 1) == 1 ? 'occorrenza' : 'occorrenze'),
          ],
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────
  // SAVE
  // ─────────────────────────────────────────────

  Widget _saveButton() {
    return ElevatedButton(onPressed: _save, child: const Text('Save'));
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    _formKey.currentState!.save();

    if (startTime != null && endTime != null) {
      final startMinutes = startTime!.hour * 60 + startTime!.minute;
      final endMinutes = endTime!.hour * 60 + endTime!.minute;
      if (endMinutes <= startMinutes) {
        _error('End time must be after start time');
        return;
      }
    }

    final event = Event(
      id: UniqueKey().toString(),
      title: title,
      description: description,
      date: startDate,
      time: startTime != null ? EventTime(start: startTime!, end: endTime) : null,
      recurrence: isRecurring
          ? RecurrenceRule(
              type: recurrenceType,
              interval: interval,
              weekdays: weekdays.isEmpty ? null : weekdays,
              dayOfMonth: dayOfMonth,
              startDate: startDate,
              endDate: endType == RecurrenceEndType.onDate ? recurrenceEndDate : null,
              maxOccurrences: endType == RecurrenceEndType.afterOccurrences ? maxOccurrences : null,
            )
          : null,
    );

    Navigator.pop(context, event);
  }

  void _error(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  // ─────────────────────────────────────────────
  // HELPERS
  // ─────────────────────────────────────────────

  Widget _dateTile({
    required String label,
    required DateTime? date,
    required ValueChanged<DateTime> onPick,
  }) {
    return ListTile(
      title: Text(label),
      subtitle: Text(date == null ? '—' : DateFormat.yMMMd().format(date)),
      onTap: () async {
        final picked = await showDatePicker(
          context: context,
          initialDate: date ?? DateTime.now(),
          firstDate: DateTime(2000),
          lastDate: DateTime(2100),
        );
        if (picked != null) onPick(picked);
      },
    );
  }

  Widget _timeTile({
    required String label,
    required TimeOfDay? time,
    required ValueChanged<TimeOfDay> onPick,
  }) {
    return ListTile(
      title: Text(label),
      subtitle: Text(time?.format(context) ?? '—'),
      onTap: () async {
        final picked = await showTimePicker(context: context, initialTime: TimeOfDay.now());
        if (picked != null) onPick(picked);
      },
    );
  }
}

String recurrenceUnit(RecurrenceType type, int interval) {
  final isSingular = interval == 1;

  switch (type) {
    case RecurrenceType.daily:
      return isSingular ? 'giorno' : 'giorni';
    case RecurrenceType.weekly:
      return isSingular ? 'settimana' : 'settimane';
    case RecurrenceType.monthly:
      return isSingular ? 'mese' : 'mesi';
    case RecurrenceType.yearly:
      return isSingular ? 'anno' : 'anni';
  }
}
