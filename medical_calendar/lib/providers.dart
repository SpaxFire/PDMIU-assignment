import 'dart:collection';

import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:medical_calendar/models/event_list_state.dart';
import 'package:medical_calendar/utils/event_sort.dart';
import 'package:medical_calendar/utils/preferences_service.dart';
import 'package:table_calendar/table_calendar.dart';

import 'package:medical_calendar/models/event.dart';
import 'package:medical_calendar/models/event_list.dart';
import 'package:medical_calendar/utils/occurrence.dart';
import 'package:medical_calendar/utils/date_utils.dart';

// This provider simply gives access to an unchanging string
final appNameProvider = Provider((ref) {
  debugPrint('Creating appNameProvider');
  return 'Medical Calendar';
});

final eventListProvider = StateNotifierProvider<EventList, EventListState>((ref) {
  final notifier = EventList();
  return notifier;
});

// This provider gives access to the count of events in the list
// It depends on eventListProvider and only notifies listeners when the count changes
final eventCountProvider = Provider<int>((ref) {
  final eventList = ref.watch(eventListProvider);
  debugPrint('Creating eventCountProvider with count ${eventList.events.length}');
  return eventList.events.length;
});

// This provider gives access to a specific event by its ID
// This allows us to watch individual events and only rebuild widgets when those items change
final eventByIdProvider = Provider.family<Event?, String>((ref, id) {
  final eventList = ref.watch(eventListProvider);
  return eventList.events.firstWhereOrNull((e) => e.id == id);
});

// IsResponsive provider with persistence
final isResponsiveProvider = StateNotifierProvider<IsResponsiveNotifier, bool>((ref) {
  return IsResponsiveNotifier();
});

// StateNotifier to manage isResponsive with persistence
class IsResponsiveNotifier extends StateNotifier<bool> {
  IsResponsiveNotifier() : super(false) {
    _loadIsResponsive();
  }

  // Load the saved isResponsive value from preferences
  Future<void> _loadIsResponsive() async {
    final isResponsive = await PreferencesService.loadIsResponsive();
    state = isResponsive;
  }

  // Toggle isResponsive and save to preferences
  Future<void> toggle() async {
    state = !state;
    await PreferencesService.saveIsResponsive(state);
  }

  // Set isResponsive to a specific value and save to preferences
  Future<void> setValue(bool value) async {
    state = value;
    await PreferencesService.saveIsResponsive(value);
  }
}

final focusedDayProvider = StateProvider<DateTime>((ref) => DateTime.now());
final selectedDayProvider = StateProvider<DateTime?>((ref) => DateTime.now());

final rangeStartProvider = StateProvider<DateTime?>((ref) => null);
final rangeEndProvider = StateProvider<DateTime?>((ref) => null);
final rangeSelectionModeProvider = StateProvider<RangeSelectionMode>(
  (ref) => RangeSelectionMode.toggledOff,
);

// Calendar format provider with persistence
final calendarFormatProvider = StateNotifierProvider<CalendarFormatNotifier, CalendarFormat>((ref) {
  return CalendarFormatNotifier();
});

// StateNotifier to manage calendar format with persistence
class CalendarFormatNotifier extends StateNotifier<CalendarFormat> {
  CalendarFormatNotifier() : super(CalendarFormat.month) {
    _loadFormat();
  }

  // Load the saved format from preferences
  Future<void> _loadFormat() async {
    final format = await PreferencesService.loadCalendarFormat();
    state = format;
  }

  // Update the format and save to preferences
  Future<void> setFormat(CalendarFormat format) async {
    state = format;
    await PreferencesService.saveCalendarFormat(format);
  }
}

final monthEventsProvider = Provider<LinkedHashMap<DateTime, List<Event>>>((ref) {
  final events = ref.watch(eventListProvider.select((state) => state.events));
  final focusedDay = ref.watch(focusedDayProvider);

  final firstDay = DateTime(focusedDay.year, focusedDay.month, 1);
  final lastDay = DateTime(focusedDay.year, focusedDay.month + 1, 0);

  final map = LinkedHashMap<DateTime, List<Event>>(equals: isSameDay, hashCode: getHashCode);

  // Initialize all days in the month
  for (var day = firstDay; !day.isAfter(lastDay); day = day.add(const Duration(days: 1))) {
    map[day] = <Event>[];
  }

  // Assign events to days
  for (final event in events) {
    for (var day = firstDay; !day.isAfter(lastDay); day = day.add(const Duration(days: 1))) {
      if (occursOn(event, day)) {
        map[day]!.add(event);
      }
    }
  }

  return map;
});

final selectedEventsProvider = Provider<List<Event>>((ref) {
  final selectedDay = ref.watch(selectedDayProvider);
  final rangeStart = ref.watch(rangeStartProvider);
  final rangeEnd = ref.watch(rangeEndProvider);
  final monthEvents = ref.watch(monthEventsProvider);

  final Map<String, Event> uniqueEvents = {};

  // Range selection
  if (rangeStart != null && rangeEnd != null) {
    final days = List.generate(
      rangeEnd.difference(rangeStart).inDays + 1,
      (i) => rangeStart.add(Duration(days: i)),
    );

    for (final day in days) {
      for (final event in monthEvents[day] ?? const []) {
        uniqueEvents[event.id] = event; // overwrite = dedupe
      }
    }
  }
  // Single day selection
  else if (selectedDay != null) {
    for (final event in monthEvents[selectedDay] ?? const []) {
      uniqueEvents[event.id] = event;
    }
  }

  final result = uniqueEvents.values.toList()..sort(compareEventsByTime);

  return result;
});
