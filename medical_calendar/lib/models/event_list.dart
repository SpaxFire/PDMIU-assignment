import 'dart:convert';
import 'dart:io';

import 'package:dart_helper_utils/dart_helper_utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:http/http.dart' as http;
import 'package:medical_calendar/models/event.dart';

// We import the kIsWeb constant to determine if we are running on the web.
// This is used to turn off some features that are not available on the web
// (i.e., file system access).
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:medical_calendar/models/event_list_state.dart';
import 'package:path_provider/path_provider.dart' as pathprovider;

class EventList extends StateNotifier<EventListState> {
  EventList() : super(EventListState.initial());

  bool _initialized = false; // safe-guard to ensure initialize() is called only once

  /// Called once at startup
  Future<void> initialize() async {
    if (_initialized) return;
    _initialized = true;

    if (kIsWeb) {
      // Web: start empty
      debugPrint('Running on web: starting with empty event list');
      state = EventListState(isLoading: false, events: []);
      return;
    }
    // Non-web: try to load cached events
    debugPrint('Running on non-web platform: loading cached events');
    final dir = await pathprovider.getApplicationDocumentsDirectory();
    final file = File('${dir.path}/events_cache.json');

    if (!await file.exists()) {
      debugPrint('No cache file found: starting with empty event list');
      state = EventListState(isLoading: false, events: []);
      return;
    }
    debugPrint('Cache file found at ${file.path}: loading events from cache');
    final jsonString = await file.readAsString();
    dynamic json = jsonDecode(jsonString);
    List<dynamic> jsonEventList = json as List<dynamic>;
    final jsonEventListOfObjects = jsonEventList.cast<Map<String, dynamic>>();
    final cachedEvents = jsonEventListOfObjects.map((jsonItem) => Event.fromJson(jsonItem)).toList();

    state = EventListState(isLoading: false, events: cachedEvents);
    debugPrint(
      "Parsed ${cachedEvents.length} events from cache file:\n${state.events.map((e) => e.toJson().encodedJsonString).toList()}",
    );
  }

  // Called explicitly by the button in the homepage
  Future<void> loadFromWeb() async {
    state = EventListState(isLoading: true, events: state.events); // set loading state

    try {
      final data = await _loadFromUrl();
      final List<dynamic> json = jsonDecode(data);

      final eventList = json.cast<Map<String, dynamic>>().map(Event.fromJson).toList();

      state = EventListState(isLoading: false, events: eventList); // reset loading state
      _persistState();
    } catch (e) {
      debugPrint('Failed to load from web: $e');

      // reset loading state
      state = EventListState(isLoading: false, events: state.events);
    }
  }

  Future<String> _loadFromUrl() async {
    final response = await http.get(
      Uri.parse(
        "https://raw.githubusercontent.com/SpaxFire/PDMIU-assignment-API/refs/heads/main/events.json",
      ),
    );
    if (response.statusCode != 200) {
      debugPrint('Failed to fetch data: ${response.statusCode}');
      throw Exception('Failed to load to-do items from network');
    }
    debugPrint('Data fetched successfully: ${response.contentLength} bytes');

    return response.body;
  }

  Future<void> _persistState() async {
    if (!kIsWeb) {
      debugPrint("Persisting state to local file events_cache.json");
      final dir = await pathprovider.getApplicationDocumentsDirectory();
      final file = File('${dir.path}/events_cache.json');

      final jsonString = jsonEncode(state.events.map((e) => e.toJson()).toList());
      if (await file.exists()) {
        debugPrint("Overwriting existing cache file.");
      } else {
        debugPrint("Creating new cache file.");
      }
      await file.writeAsString(jsonString);
    } else {
      debugPrint(
        'Persistence is disabled on web platform. Printing state instead:\n${state.events.map((e) => e.toJson().encodedJsonString).toList()}',
      );
    }
  }

  void createEvent(Event event) {
    debugPrint('Created event: ${event.title}');
    state = EventListState(isLoading: false, events: [...state.events, event]);
    _persistState();
  }

  void updateEvent(Event updatedEvent) {
    debugPrint('Updated event: ${updatedEvent.title}');
    state = EventListState(
      isLoading: false,
      events: [
        for (final e in state.events)
          if (e.id == updatedEvent.id) updatedEvent else e,
      ],
    );
    _persistState();
  }

  void deleteEvent(String id) {
    final eventToDelete = state.events.firstWhereOrNull((e) => e.id == id);
    if (eventToDelete != null) {
      debugPrint('Deleted event: ${eventToDelete.title}');
      state = EventListState(isLoading: false, events: state.events.where((e) => e.id != id).toList());
      _persistState();
    } else {
      debugPrint('Event with id $id not found');
    }
  }
}
