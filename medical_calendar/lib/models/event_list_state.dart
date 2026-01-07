import 'package:medical_calendar/models/event.dart';

class EventListState {
  final bool isLoading;
  final List<Event> events;

  const EventListState({required this.isLoading, required this.events});

  factory EventListState.initial() => const EventListState(isLoading: false, events: []);
}
