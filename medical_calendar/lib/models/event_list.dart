import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:medical_calendar/models/event.dart';

// We import the kIsWeb constant to determine if we are running on the web.
// This is used to turn off some features that are not available on the web
// (i.e., file system access).
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:medical_calendar/models/event_time.dart';
import 'package:medical_calendar/models/recurrence_rule.dart';
import 'package:path_provider/path_provider.dart' as pathprovider;
import 'package:uuid/uuid.dart';

const _uuid = Uuid();

class EventList extends StateNotifier<List<Event>> {
  EventList() : super(const []);

  void initialize() {
    // Logic to initialize the state: load a JSON representation of the events list from local storage
    // ONLY if not running on the web (kIsWeb == false)
    if (!kIsWeb) {
      // Determine full cache path
      pathprovider.getApplicationDocumentsDirectory().then((dir) async {
        final file = File('${dir.path}/events_cache.json');
        if (await file.exists()) {
          final jsonString = await file.readAsString();
          final List<dynamic> jsonList = jsonDecode(jsonString);
          state = jsonList.map((json) => Event.fromJson(json)).toList();
        }
      });
    }
    state = [
      Event(
        id: _uuid.v4(),
        title: 'Gym',
        description: 'Go to the gym for a workout session',
        date: DateTime.now(),
        recurrence: RecurrenceRule(
          type: RecurrenceType.weekly,
          weekdays: {DateTime.monday, DateTime.wednesday, DateTime.thursday},
        ),
      ),
      Event(
        id: _uuid.v4(),
        title: 'Pay Rent',
        date: DateTime.now(),
        description: 'Pay the monthly rent for the apartment',
        recurrence: RecurrenceRule(type: RecurrenceType.monthly, dayOfMonth: 1),
      ),
      Event(
        id: _uuid.v4(),
        title: 'Doctor Appointment',
        date: DateTime(2026, 1, 15),
        time: EventTime(
          start: const TimeOfDay(hour: 9, minute: 30),
          end: const TimeOfDay(hour: 10, minute: 15),
        ),
      ),
      Event(
        id: _uuid.v4(),
        title: 'Take medication',
        date: DateTime(2026, 1, 15),
        time: EventTime(start: const TimeOfDay(hour: 8, minute: 0)),
      ),
      Event(
        id: _uuid.v4(),
        title: 'Smoke the peace pipe',
        date: DateTime(2026, 1, 15),
        time: EventTime(
          start: const TimeOfDay(hour: 10, minute: 10),
          end: const TimeOfDay(hour: 10, minute: 25),
        ),
      ),
      Event(
        id: _uuid.v4(),
        title: 'Meeting with Bob',
        date: DateTime.now(),
        description: 'Meeting with Bob to discuss medical calendar project',
        time: EventTime(
          start: const TimeOfDay(hour: 8, minute: 10),
          end: const TimeOfDay(hour: 10, minute: 25),
        ),
        recurrence: RecurrenceRule(type: RecurrenceType.monthly, dayOfMonth: 17),
      ),
      Event(
        id: _uuid.v4(),
        title: 'Blood Test',
        date: DateTime(2026, 1, 20),
        recurrence: RecurrenceRule(
          type: RecurrenceType.weekly,
          weekdays: {DateTime.wednesday},
          // no startDate
          endDate: DateTime(2026, 7, 1),
        ),
      ),
      Event(id: _uuid.v4(), title: 'Physiotherapy', date: DateTime(2026, 1, 2)),
      Event(
        id: _uuid.v4(),
        title: 'Flu vaccine',
        date: DateTime(2026, 1, 19),
        recurrence: RecurrenceRule(type: RecurrenceType.yearly, startDate: DateTime(2026, 1, 20)),
      ),
      Event(
        id: '1',
        title: 'Take medicine every 2 days for 10 days',
        date: DateTime(2026, 1, 1),
        recurrence: RecurrenceRule(
          type: RecurrenceType.daily,
          interval: 2,
          startDate: DateTime(2026, 2, 1),
          endDate: DateTime(2026, 2, 10),
        ),
      ),
      Event(
        id: '2',
        title: 'Take medicine Every 3 weeks on Monday & Friday',
        date: DateTime(2026, 1, 1),
        recurrence: RecurrenceRule(
          type: RecurrenceType.weekly,
          interval: 3,
          weekdays: {DateTime.monday, DateTime.friday},
        ),
      ),
      Event(
        id: '3',
        title: 'Take medicine Every 2 months on the 1st',
        date: DateTime(2025, 12, 1),
        recurrence: RecurrenceRule(type: RecurrenceType.monthly, interval: 2, dayOfMonth: 31),
      ),
      Event(
        id: '4',
        title: 'Take medicine Every 5 days',
        date: DateTime(2026, 1, 1),
        recurrence: RecurrenceRule(
          type: RecurrenceType.daily,
          interval: 5,
          startDate: DateTime(2026, 2, 1),
          endDate: DateTime(2026, 3, 31),
        ),
      ),
      Event(
        id: 'med-1',
        title: 'Take medicine',
        date: DateTime(2026, 1, 1),
        recurrence: RecurrenceRule(
          type: RecurrenceType.weekly,
          interval: 1,
          weekdays: {DateTime.monday, DateTime.thursday},
          maxOccurrences: 12,
        ),
      ),
      Event(
        id: 'med-2',
        title: 'Test',
        date: DateTime(2026, 1, 1),
        recurrence: RecurrenceRule(type: RecurrenceType.yearly, interval: 2, maxOccurrences: 12),
      ),
      Event(
        id: "5",
        title: "Event that happens 5 times",
        date: DateTime(2026, 2, 1),
        recurrence: RecurrenceRule(type: RecurrenceType.daily, maxOccurrences: 5),
      ),
    ];
  }

  void _persistState() {
    // Logic to persist the state: save a JSON representation of the events list to local storage
    // ONLY if not running on the web (kIsWeb == false)
    if (!kIsWeb) {
      // Determine full cache path
      pathprovider.getApplicationDocumentsDirectory().then((dir) async {
        final file = File('${dir.path}/events_cache.json');
        final jsonString = jsonEncode(state.map((e) => e.toJson()).toList());
        await file.writeAsString(jsonString);
      });
    }
  }

  void createEvent(Event event) {
    debugPrint('Created event: ${event.toJson()}');
    state = [...state, event];
    _persistState();
  }

  void updateEvent(Event updatedEvent) {
    debugPrint('Updated event: ${updatedEvent.toJson()}');
    state = [
      for (final e in state)
        if (e.id == updatedEvent.id) updatedEvent else e,
    ];
    _persistState(); // persist after updating
  }

  void deleteEvent(String id) {
    debugPrint('Deleted event with id: $id');
    state = state.where((e) => e.id != id).toList();
    _persistState();
  }
}
