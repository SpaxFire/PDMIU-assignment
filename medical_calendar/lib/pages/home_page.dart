import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:medical_calendar/utils/event_time_formatter.dart';
import 'package:table_calendar/table_calendar.dart';

import 'package:medical_calendar/models/event.dart';
import 'package:medical_calendar/providers.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final focusedDay = ref.watch(focusedDayProvider);
    final selectedDay = ref.watch(selectedDayProvider);
    final rangeStart = ref.watch(rangeStartProvider);
    final rangeEnd = ref.watch(rangeEndProvider);
    final rangeMode = ref.watch(rangeSelectionModeProvider);
    final calendarFormat = ref.watch(calendarFormatProvider);
    final selectedEvents = ref.watch(selectedEventsProvider);
    final monthEvents = ref.watch(monthEventsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('TableCalendar - Events')),
      body: Column(
        children: [
          TableCalendar<Event>(
            locale: "it_IT",
            firstDay: DateTime.utc(2020, 1, 1),
            lastDay: DateTime.utc(2030, 12, 31),
            focusedDay: focusedDay,
            calendarFormat: calendarFormat,
            rangeSelectionMode: rangeMode,
            selectedDayPredicate: (day) => isSameDay(selectedDay, day),
            rangeStartDay: rangeStart,
            rangeEndDay: rangeEnd,
            startingDayOfWeek: StartingDayOfWeek.monday,
            eventLoader: (day) => monthEvents[day] ?? [],
            calendarStyle: const CalendarStyle(outsideDaysVisible: false),
            onDaySelected: (selected, focused) {
              if (!isSameDay(selectedDay, selected)) {
                ref.read(selectedDayProvider.notifier).state = selected;
                ref.read(focusedDayProvider.notifier).state = focused;

                ref.read(rangeStartProvider.notifier).state = null;
                ref.read(rangeEndProvider.notifier).state = null;
                ref.read(rangeSelectionModeProvider.notifier).state = RangeSelectionMode.toggledOff;
              }
            },
            onRangeSelected: (start, end, focused) {
              ref.read(selectedDayProvider.notifier).state = null;
              ref.read(focusedDayProvider.notifier).state = focused;
              ref.read(rangeStartProvider.notifier).state = start;
              ref.read(rangeEndProvider.notifier).state = end;
              ref.read(rangeSelectionModeProvider.notifier).state = RangeSelectionMode.toggledOn;
            },
            onFormatChanged: (format) {
              ref.read(calendarFormatProvider.notifier).state = format;
            },
            onPageChanged: (focused) {
              ref.read(focusedDayProvider.notifier).state = focused;

              // Warm up next & previous month's events
              ref.read(monthEventsProvider);
            },
          ),
          const SizedBox(height: 8),
          Expanded(
            child: ListView.builder(
              itemCount: selectedEvents.length,
              itemBuilder: (context, index) {
                final event = selectedEvents[index];

                return Container(
                  margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    border: Border.all(),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: ListTile(
                    title: Text(event.title),
                    leading: Text(formatEventTime(context, event)),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
