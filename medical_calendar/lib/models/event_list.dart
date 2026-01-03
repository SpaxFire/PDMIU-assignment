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

  void addEvent(Event event) {
    state = [...state, event];
    _persistState();
  }

  void removeEvent(String id) {
    state = state.where((e) => e.id != id).toList();
    _persistState();
  }
}
