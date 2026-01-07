import 'package:flutter/material.dart';

class RecurrenceToggle extends StatelessWidget {
  final bool value;
  final ValueChanged<bool> onChanged;

  const RecurrenceToggle({super.key, required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return SwitchListTile(title: const Text('Ricorrente'), value: value, onChanged: onChanged);
  }
}
