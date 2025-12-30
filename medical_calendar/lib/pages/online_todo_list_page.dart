import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:medical_calendar/providers.dart';
import '../widgets/todo_item_viewer.dart';

class OnlineTodoListPage extends ConsumerWidget {
  const OnlineTodoListPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncTodos = ref.watch(onlineTodoProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text('Online To-Do List'),
        actions: [
          IconButton(
            icon: Icon(Icons.refresh),
            onPressed: () {
              ref.invalidate(onlineTodoProvider, asReload: true);
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: asyncTodos.when(
                data: (todoList) {
                  return ListView.separated(
                    itemCount: todoList.length,
                    itemBuilder: (context, index) {
                      return TodoItemViewer(todoList[index], editable: false);
                    },
                    separatorBuilder: (context, index) => SizedBox(height: 20),
                  );
                },
                error: (error, stacktrace) {
                  return Center(child: Text('Error: $error'));
                },
                loading: () {
                  return Center(child: CircularProgressIndicator());
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
