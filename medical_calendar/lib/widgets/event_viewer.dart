import 'package:flutter/material.dart';
import 'package:medical_calendar/models/event.dart';
import 'package:medical_calendar/pages/view_event_page.dart';
import 'package:medical_calendar/utils/formatting.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

class EventViewer extends StatelessWidget {
  final Event event;
  final DateTime? selectedDay;

  const EventViewer(this.event, this.selectedDay, {super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isAllDay = event.isAllDay();
    final isRecurrent = event.isRecurrent();
    final String recLabel = recurrenceLabel(event);
    final backgroundColor = isAllDay
        ? scheme.primary
        : isRecurrent
        ? scheme.tertiary
        : scheme.surface;

    final foregroundColor = isAllDay
        ? scheme.onPrimary
        : isRecurrent
        ? scheme.onTertiary
        : scheme.onSurface;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        child: Ink(
          decoration: BoxDecoration(
            color: backgroundColor,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: scheme.outline),
          ),
          child: InkWell(
            overlayColor: WidgetStateProperty.resolveWith<Color?>((states) {
              if (states.contains(WidgetState.pressed)) {
                return scheme.primaryContainer.withAlpha(128);
              }
              return null;
            }),
            borderRadius: BorderRadius.circular(12),
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => ViewEventPage(eventId: event.id, selectedDay: selectedDay),
                ),
              );
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              child: Row(
                children: [
                  // Time column
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6.0),
                    child: SizedBox(
                      width: kIsWeb ? 110 : 90,
                      child: Text(
                        textAlign: TextAlign.center,
                        event.time == null ? '' : formatEventTime(context, event),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: foregroundColor,
                          fontWeight: FontWeight.bold,
                          fontSize: kIsWeb ? 16 : 12,
                          fontStyle: isAllDay ? FontStyle.italic : FontStyle.normal,
                        ),
                      ),
                    ),
                  ),

                  // Title
                  Expanded(
                    child: Text(
                      event.title,
                      style: kIsWeb
                          ? theme.textTheme.bodyLarge?.copyWith(
                              color: foregroundColor,
                              fontWeight: isAllDay || isRecurrent ? FontWeight.w500 : FontWeight.bold,
                            )
                          : theme.textTheme.bodyMedium?.copyWith(
                              color: foregroundColor,
                              fontWeight: isAllDay || isRecurrent ? FontWeight.w500 : FontWeight.bold,
                            ),
                      overflow: TextOverflow.fade,
                    ),
                  ),

                  const SizedBox(width: 12),

                  if (recLabel != '')
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.repeat, size: 14, color: scheme.onPrimary),
                        const SizedBox(width: 6),
                        Text(
                          recLabel,
                          style: TextStyle(fontSize: kIsWeb ? 16 : 10, color: scheme.onPrimary),
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
