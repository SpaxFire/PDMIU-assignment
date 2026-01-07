import 'package:flutter/material.dart';

class TimeTile extends StatelessWidget {
  const TimeTile({super.key, required this.label, required this.time, required this.onPick});

  final String label;
  final TimeOfDay? time;
  final ValueChanged<TimeOfDay?> onPick;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(label),
      subtitle: Text(time?.format(context) ?? '—'),
      trailing: time != null
          ? IconButton(icon: const Icon(Icons.clear), onPressed: () => onPick(null))
          : null,
      onTap: () async {
        final picked = await showTimePicker(context: context, initialTime: time ?? TimeOfDay.now());
        if (picked != null) onPick(picked);
      },
    );
  }
}
