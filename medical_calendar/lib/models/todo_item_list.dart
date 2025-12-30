import 'package:flutter_riverpod/legacy.dart';
import 'package:medical_calendar/models/todo_item.dart';

class TodoItemList extends StateNotifier<List<TodoItem>> {
  // Since we extend StateNotifier, we need to call the super constructor
  // with the initial state of our list, which is an empty list.
  // The internal data of our StateNotifier will be stored in the "state" property.
  // Each time the "state" property is updated, Riverpod will notify all listeners of this provider.
  TodoItemList() : super([]);

  void initialize() {
    // Here you could add code to load the initial state from disk or a database

    // Load data from JSON
    // final todoList = ...

    // state = todoList;
  }

  void _persistState() {
    // Here you could add code to persist the state to disk or a database

    // Turn state into a JSON string
    // final jsonString = jsonEncode(state.map((item) => item.toJson()).toList();

    // localStorage.setItem('todo_list', jsonString);
    // File('todo_list.json').writeAsStringSync(jsonString);
  }

  TodoItem addRandomTodo() {
    final item = TodoItem.createRandom();
    state = [...state, item];
    _persistState();
    return item;
  }

  void addTodo(TodoItem item) {
    state = [...state, item];
    _persistState();
  }

  void removeTodo(String id) {
    state = state.where((item) => item.id != id).toList();
    _persistState();
  }

  void toggleTodoDone(String id) {
    final newItems = [
      for (final item in state)
        if (item.id == id) item.copyAsDone(!item.done) else item,
    ];

    state = newItems;

    _persistState();
  }

  void setTodoDone(String id, bool done) {
    final newItems = [
      for (final item in state)
        if (item.id == id) item.copyAsDone(done) else item,
    ];

    state = newItems;

    _persistState();
  }

  void replaceTodo(TodoItem newItem) {
    final newItems = [
      for (final item in state)
        if (item.id == newItem.id) newItem else item,
    ];

    state = newItems;

    _persistState();
  }

  void clearTodo() {
    state = [];

    _persistState();
  }
}
