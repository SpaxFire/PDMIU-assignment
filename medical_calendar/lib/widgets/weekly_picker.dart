import 'package:flutter/material.dart';
import 'package:medical_calendar/widgets/weekday_picker.dart';

class WeeklyPickerFormField extends StatelessWidget {
  final Set<int> selectedDays;
  final ValueChanged<Set<int>> onChanged;

  const WeeklyPickerFormField({super.key, required this.selectedDays, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return FormField<Set<int>>(
      initialValue: selectedDays,
      validator: (value) => (value == null || value.isEmpty) ? 'Seleziona almeno un giorno' : null,
      builder: (field) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 8.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            WeekdayPicker(
              selectedDays: field.value ?? {},
              onChanged: (value) {
                field.didChange(value);
                onChanged(value);
              },
            ),
            if (field.hasError)
              Padding(
                padding: const EdgeInsets.only(left: 12, top: 4),
                child: Text(
                  field.errorText!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error, fontSize: 12),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
