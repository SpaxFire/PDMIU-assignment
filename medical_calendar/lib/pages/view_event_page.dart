import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:medical_calendar/pages/edit_event_page.dart';
import 'package:medical_calendar/providers.dart';
import 'package:medical_calendar/utils/formatting.dart';
import 'package:medical_calendar/utils/occurrence.dart';

class ViewEventPage extends ConsumerWidget {
  final String eventId;
  final DateTime? selectedDay;

  const ViewEventPage({super.key, required this.eventId, this.selectedDay});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final event = ref.watch(eventByIdProvider(eventId));
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    if (event == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Evento non trovato')),
        body: const Center(child: Text('Evento non trovato o eliminato.')),
      );
    }

    final String recLabel = detailedRecurrenceLabel(event);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dettagli evento'),
        actions: [
          Tooltip(
            message: "Modifica evento",
            child: IconButton(
              icon: const Icon(Icons.edit_outlined),
              onPressed: () {
                // navigate to edit page
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => EditEventPage(eventId: event.id)),
                );
              },
            ),
          ),
          Tooltip(
            message: "Elimina evento",
            child: IconButton(
              icon: const Icon(Icons.delete_outline_rounded),
              onPressed: () async {
                // Async-safe delete
                final confirmed = await showDialog<bool>(
                  context: context,
                  builder: (dialogContext) => AlertDialog(
                    title: const Text('Conferma eliminazione'),
                    content: Text.rich(
                      TextSpan(
                        children: [
                          const TextSpan(text: 'Sei sicuro di voler eliminare l\'evento '),
                          TextSpan(
                            text: event.title,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          const TextSpan(text: '?'),
                        ],
                      ),
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.of(dialogContext).pop(false),
                        child: const Text('Annulla'),
                      ),
                      TextButton(
                        onPressed: () => Navigator.of(dialogContext).pop(true),
                        child: const Text('Elimina', style: TextStyle(color: Colors.red)),
                      ),
                    ],
                  ),
                );

                if (confirmed != true) return;

                // Delete event
                ref.read(eventListProvider.notifier).deleteEvent(event.id);

                // Show snackbar safely
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text.rich(
                        TextSpan(
                          children: [
                            const TextSpan(text: 'Evento '),
                            TextSpan(
                              text: event.title,
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                            const TextSpan(text: ' eliminato'),
                          ],
                        ),
                      ),
                    ),
                  );
                  Navigator.of(context).pop(); // go back
                }
              },
            ),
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
                event.hasEndDate()
                    ? '${MaterialLocalizations.of(context).formatFullDate(event.recurrence!.startDate ?? event.date)} - ${MaterialLocalizations.of(context).formatFullDate(event.recurrence!.endDate!)}'
                    : MaterialLocalizations.of(context).formatFullDate(event.date),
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

            if (event.hasMaxOccurrences() && selectedDay != null) ...[
              const SizedBox(height: 8),
              _InfoRow(
                icon: Icons.format_list_numbered_rounded,
                child: Text(
                  'Occorrenza n. ${countOccurrencesUpTo(event, selectedDay!)}/${event.recurrence!.maxOccurrences}',
                  style: theme.textTheme.bodyLarge,
                ),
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
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Icon(icon, size: 20),
        const SizedBox(width: 12),
        Expanded(child: child),
      ],
    );
  }
}
