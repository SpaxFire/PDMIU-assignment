import 'package:flutter/material.dart';

class TimeTile extends StatelessWidget {
  const TimeTile({
    super.key,
    required this.label,
    required this.time,
    required this.onPick,
    this.enabled = true,
  });

  final String label;
  final TimeOfDay? time;
  final ValueChanged<TimeOfDay?> onPick;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      ignoring: !enabled,
      child: Opacity(
        opacity: enabled ? 1.0 : 0.5,
        child: ListTile(
          title: Text(label),
          subtitle: Text(time?.format(context) ?? '—'),
          trailing: enabled && time != null
              ? IconButton(icon: const Icon(Icons.clear), onPressed: () => onPick(null))
              : null,
          onTap: enabled
              ? () async {
                  final picked = await showTimePicker(
                    context: context,
                    initialTime: time ?? TimeOfDay.now(),
                  );
                  if (picked != null) onPick(picked);
                }
              : null,
        ),
      ),
    );
  }
}
