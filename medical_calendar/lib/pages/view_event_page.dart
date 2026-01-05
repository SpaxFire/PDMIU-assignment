import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:medical_calendar/providers.dart';
import 'package:medical_calendar/utils/formatting.dart';

class ViewEventPage extends ConsumerWidget {
  final String eventId;

  const ViewEventPage({super.key, required this.eventId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final event = ref.watch(eventByIdProvider(eventId));
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final String recLabel = detailedRecurrenceLabel(event);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dettagli evento'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            onPressed: () {
              // Navigator.push(...)
            },
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline_rounded),
            onPressed: () {
              // confirm & delete
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// Title
            Text(
              event.title,
              style: theme.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 16),

            /// Time
            _InfoRow(
              icon: Icons.schedule,
              child: Text(formatEventTime(context, event), style: theme.textTheme.bodyLarge),
            ),

            const SizedBox(height: 8),

            /// Date
            _InfoRow(
              icon: Icons.calendar_today,
              child: Text(
                MaterialLocalizations.of(context).formatFullDate(event.date),
                style: theme.textTheme.bodyLarge,
              ),
            ),

            if (recLabel != '') ...[
              const SizedBox(height: 8),
              _InfoRow(
                icon: Icons.repeat,
                child: Text(recLabel, style: theme.textTheme.bodyLarge),
              ),
            ],

            const SizedBox(height: 16),
            const Divider(),
            const SizedBox(height: 16),

            /// Description header
            Text(
              'Descrizione',
              style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 8),

            /// Description body
            if (event.description != null && event.description!.isNotEmpty)
              Text(event.description!, style: theme.textTheme.bodyMedium)
            else
              Text(
                'Nessuna descrizione',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                  fontStyle: FontStyle.italic,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final Widget child;

  const _InfoRow({required this.icon, required this.child});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20),
        const SizedBox(width: 12),
        Expanded(child: child),
      ],
    );
  }
}
