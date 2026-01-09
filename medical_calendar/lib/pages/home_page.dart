import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:medical_calendar/pages/create_event_page.dart';
import 'package:medical_calendar/utils/formatting.dart';
import 'package:medical_calendar/widgets/evento_count_widget.dart';
import 'package:table_calendar/table_calendar.dart';

import 'package:medical_calendar/widgets/event_viewer.dart';
import 'package:medical_calendar/models/event.dart';
import 'package:medical_calendar/providers.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final eventState = ref.watch(eventListProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Calendario Medico'),
        actions: [
          Tooltip(
            message: "Scarica eventi dal web",
            child: IconButton(
              icon: const Icon(Icons.cloud_download_outlined),
              onPressed: () {
                ref.read(eventListProvider.notifier).loadFromWeb();
              },
            ),
          ),
          Tooltip(
            message: ref.read(isResponsiveProvider.notifier).state
                ? 'Disattiva modalità responsiva'
                : 'Attiva modalità responsiva',
            child: IconButton(
              icon: const Icon(Icons.aspect_ratio),
              onPressed: () {
                ref.read(isResponsiveProvider.notifier).state = !ref
                    .read(isResponsiveProvider.notifier)
                    .state;
              },
            ),
          ),
        ],
      ),
      floatingActionButton: Tooltip(
        message: "Aggiungi nuovo evento",
        child: FloatingActionButton(
          child: Icon(Icons.add),
          onPressed: () async {
            final selectedDay = ref.read(selectedDayProvider) ?? DateTime.now();

            final event = await Navigator.of(
              context,
            ).push<Event>(MaterialPageRoute(builder: (_) => CreateEventPage(selectedDay: selectedDay)));

            if (event != null) {
              ref.read(eventListProvider.notifier).createEvent(event);
            }
          },
        ),
      ),
      body: eventState.isLoading
          ? const Center(child: CircularProgressIndicator())
          : Stack(
              children: [
                _buildCalendarBody(context, ref),

                Positioned(left: 12, bottom: 12, child: EventCountWidget()),
              ],
            ),
    );
  }
}

Widget _buildCalendarBody(BuildContext context, WidgetRef ref) {
  final focusedDay = ref.watch(focusedDayProvider);
  final selectedDay = ref.watch(selectedDayProvider);
  final rangeStart = ref.watch(rangeStartProvider);
  final rangeEnd = ref.watch(rangeEndProvider);
  final rangeMode = ref.watch(rangeSelectionModeProvider);
  final calendarFormat = ref.watch(calendarFormatProvider);
  final selectedEvents = ref.watch(selectedEventsProvider);
  final monthEvents = ref.watch(monthEventsProvider);
  final isResponsive = ref.watch(isResponsiveProvider);
  final theme = Theme.of(context);
  final scheme = theme.colorScheme;
  final screenHeight = MediaQuery.of(context).size.height;

  WidgetsBinding.instance.addPostFrameCallback((_) {
    final notifier = ref.read(calendarFormatProvider.notifier);
    if (!kIsWeb || isResponsive) {
      if (screenHeight < 400) {
        notifier.state = CalendarFormat.week;
      } else if (screenHeight < 600) {
        notifier.state = CalendarFormat.twoWeeks;
      } else {
        notifier.state = CalendarFormat.month;
      }
    }
  });

  return SafeArea(
    child: CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: TableCalendar<Event>(
            locale: 'it_IT',
            firstDay: DateTime.utc(2020, 1, 1),
            lastDay: DateTime.utc(2030, 12, 31),
            focusedDay: focusedDay,
            rowHeight: 48,
            daysOfWeekHeight: 28,
            calendarFormat: calendarFormat,
            availableCalendarFormats: calendarFormats(context),
            daysOfWeekStyle: DaysOfWeekStyle(
              dowTextFormatter: (date, locale) =>
                  DateFormat.EEEE(locale).format(date).capitalize().substring(0, 3),
            ),
            rangeSelectionMode: rangeMode,
            selectedDayPredicate: (day) => isSameDay(selectedDay, day),
            rangeStartDay: rangeStart,
            rangeEndDay: rangeEnd,
            startingDayOfWeek: StartingDayOfWeek.monday,
            eventLoader: (day) => monthEvents[day] ?? [],
            headerStyle: HeaderStyle(
              titleTextFormatter: (date, locale) => DateFormat.yMMMM(locale).format(date).capitalize(),
              formatButtonVisible: !isResponsive, // hidden in responsive mode
            ),
            calendarStyle: CalendarStyle(
              outsideDaysVisible: false,

              todayDecoration: BoxDecoration(
                color: scheme.primary.withAlpha(153),
                shape: BoxShape.circle,
              ),

              selectedDecoration: BoxDecoration(color: scheme.primary, shape: BoxShape.circle),
            ),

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
            },
          ),
        ),

        const SliverToBoxAdapter(child: SizedBox(height: 8)),
        SliverList(
          delegate: SliverChildBuilderDelegate(
            (context, index) => EventViewer(selectedEvents[index], selectedDay),
            childCount: selectedEvents.length,
          ),
        ),
      ],
    ),
  );
}
