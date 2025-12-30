// State-containing providers exposed by Riverpod

import 'dart:convert';
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:riverpod/riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart' as pathprovider;
import 'package:path/path.dart' as path;

import 'models/custom_theme_data.dart';
import 'models/todo_item.dart';
import 'models/todo_item_list.dart';

// We import the kIsWeb constant to determine if we are running on the web.
// This is used to turn off some features that are not available on the web
// (i.e., file system access).
import 'package:flutter/foundation.dart' show kIsWeb;

// This provider simply gives access to an unchanging string
final appNameProvider = Provider((ref) {
  debugPrint('Creating appNameProvider');
  return 'To-do app® v1.0';
});

// This provider gives access to a single state object, the custom theme data
final customThemeProvider = StateProvider<CustomThemeData>((ref) {
  debugPrint('Creating customThemeProvider');
  return CustomThemeData.random();
});

// This provider gives access to a list of to-do items, managed by the TodoItemList class
// This is a slightly more complex provider, as it uses StateNotifierProvider to manage state
final todoListProvider = StateNotifierProvider((ref) {
  debugPrint('Creating todoListProvider');
  return TodoItemList();
});

// This provider gives access to the count of to-do items in the list
// It depends on todoListProvider and only notifies listeners when the count changes
final todoCountProvider = Provider<int>((ref) {
  final todoList = ref.watch(todoListProvider);
  debugPrint('Creating todoCountProvider with count ${todoList.length}');
  return todoList.length;
});

// This provider gives access to a specific to-do item by its ID
// This allows us to watch individual items and only rebuild widgets when those items change
final todoItemProviderById = Provider.family<TodoItem, String>((ref, param) {
  final todoList = ref.watch(todoListProvider);
  return todoList.firstWhere((item) => item.id == param);
});

Future<String> _loadFromUrl(String url) async {
  final response = await http.get(Uri.parse(url));
  if (response.statusCode != 200) {
    debugPrint('Failed to fetch data: ${response.statusCode}');
    throw Exception('Failed to load to-do items from network');
  }
  debugPrint('Data fetched successfully: ${response.contentLength} bytes');

  return response.body;
}

Future<String> _cachedLoadFromUrl(String url, String cacheFilename) async {
  // TODO: this function could be improved by
  // - adding cache expiration,
  // - adding cache support for the web platform (using local storage, for instance)

  if (kIsWeb) {
    debugPrint('Running on web platform: skipping cache check');
    return _loadFromUrl(url);
  } else {
    // Determine full cache path
    final cacheDir = await pathprovider.getTemporaryDirectory();
    final cachePath = path.join(cacheDir.path, cacheFilename);
    debugPrint('Cache path: $cachePath');

    final cacheFile = File(cachePath);
    if (await cacheFile.exists()) {
      debugPrint('Cache hit: Loading data from cache at $cachePath');

      // Cache hit, we can load from file
      final cachedData = await cacheFile.readAsString();

      return cachedData;
    } else {
      debugPrint('Cache miss: No cache found at $cachePath');

      // Cache miss, we must load the data from the network
      final freshData = await _loadFromUrl(url);

      await cacheFile.writeAsString(freshData);

      return freshData;
    }
  }
}

final onlineTodoProvider = FutureProvider<List<TodoItem>>((ref) async {
  debugPrint('Creating onlineTodoProvider');

  // Simulate network delay
  await Future.delayed(Duration(seconds: 2));

  debugPrint('Fetching to-do items...');
  final data = await _cachedLoadFromUrl(
    'https://raw.githubusercontent.com/SpaxFire/PDMIU-assignment/refs/heads/main/test.json?token=GHSAT0AAAAAADRTDBUTG6VJMVTNBZP746NQ2KUG4OQ',
    'todos.json',
  );

  // JSON decoding
  dynamic json = jsonDecode(data);
  List<dynamic> jsonTodoList = json as List<dynamic>;
  final jsonTodoListOfObjects = jsonTodoList.cast<Map<String, dynamic>>();
  final todoList = jsonTodoListOfObjects.map((jsonItem) => TodoItem.fromJson(jsonItem)).toList();

  debugPrint("Parsed ${todoList.length} to-do items");

  todoList.shuffle();

  return todoList;
});

final onlineTodoItemProviderById = Provider.family<TodoItem, String>((ref, param) {
  final todoList = ref
      .watch(onlineTodoProvider)
      .when(data: (data) => data, error: (error, stackTrace) => [], loading: () => []);
  return todoList.firstWhere((item) => item.id == param);
});
