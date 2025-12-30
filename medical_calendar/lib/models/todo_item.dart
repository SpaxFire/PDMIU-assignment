import 'dart:math';

import 'package:uuid/uuid.dart';

const _randomTitles = ['Do laundry', 'Clean up', 'Cook lunch', 'Do shopping', 'Buy Christmas gifts'];

const _uuid = Uuid();

class TodoItem {
  static final Random _rnd = Random();

  final String id;
  final String title;
  final String? description;
  final bool done;

  const TodoItem(this.id, this.title, {this.description, this.done = false});

  TodoItem copyAsDone(bool markAsDone) {
    return TodoItem(id, title, description: description, done: markAsDone);
  }

  @override
  String toString() {
    return "$id $title, ${done ? 'done' : 'not done'}";
  }

  static TodoItem createRandom() {
    return TodoItem(
      _uuid.v4(),
      _randomTitles[_rnd.nextInt(_randomTitles.length)],
      done: _rnd.nextBool(),
    );
  }

  static TodoItem fromJson(Map<String, dynamic> json) {
    if (json['id'] is! int) {
      // Handle case where id is a float
      throw ArgumentError('ID must be int');
    }

    return TodoItem(
      (json['id'] as int).toString(),
      json['title'] as String,
      done: json['completed'] as bool,
    );
  }

  Map<String, dynamic> toJson() {
    return {'id': id, 'title': title, 'completed': done};
  }
}
