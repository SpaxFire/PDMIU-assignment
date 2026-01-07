import 'package:flutter/material.dart';

class WeekdayPicker extends StatelessWidget {
  final Set<int> selectedDays;
  final ValueChanged<Set<int>> onChanged;

  const WeekdayPicker({super.key, required this.selectedDays, required this.onChanged});

  static const _labels = ['Lun', 'Mar', 'Mer', 'Gio', 'Ven', 'Sab', 'Dom'];

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: List.generate(7, (i) {
        final day = i + 1;

        return FilterChip(
          label: Text(_labels[i]),
          selected: selectedDays.contains(day),
          onSelected: (selected) {
            final next = Set<int>.from(selectedDays);
            selected ? next.add(day) : next.remove(day);
            onChanged(next);
          },
        );
      }),
    );
  }
}
