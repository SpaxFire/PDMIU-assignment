import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:medical_calendar/widgets/todo_item_count_widget.dart';

import '../models/custom_theme_data.dart';
import '../providers.dart';
import '../widgets/todo_item_viewer.dart';
import 'online_todo_list_page.dart';
import 'responsive_page.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: Text(ref.watch(appNameProvider)),
        actions: [
          IconButton(
            icon: Icon(Icons.info),
            onPressed: () {
              Navigator.of(context).push(MaterialPageRoute(builder: (context) => ResponsivePage()));
            },
          ),
          IconButton(
            icon: Icon(Icons.refresh),
            onPressed: () {
              // Let's refresh the theme
              final themeNotifier = ref.read(customThemeProvider.notifier);
              themeNotifier.state = CustomThemeData.random();
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        child: Icon(Icons.add),
        onPressed: () {
          final todoItemList = ref.read(todoListProvider.notifier);
          final newTodo = todoItemList.addRandomTodo();

          debugPrint('Added new to-do item: $newTodo');
        },
      ),
      body: Padding(
        padding: const EdgeInsets.all(10),
        child: SafeArea(
          minimum: EdgeInsets.all(10),
          child: Column(
            children: [
              Expanded(child: const _ResponsiveHomePageContent()),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  ElevatedButton(
                    onPressed: () {
                      Navigator.of(
                        context,
                      ).push(MaterialPageRoute(builder: (context) => OnlineTodoListPage()));
                    },
                    child: Text('Online To-Do List'),
                  ),
                  ElevatedButton(
                    onPressed: () {
                      Navigator.of(
                        context,
                      ).push(MaterialPageRoute(builder: (context) => ResponsivePage()));
                    },
                    child: Text('Responsive UI'),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              TodoItemCountWidget(),
            ],
          ),
        ),
      ),
    );
  }
}

// This internal widget handles the responsive layout of the home page's content.
class _ResponsiveHomePageContent extends ConsumerWidget {
  const _ResponsiveHomePageContent();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final todoList = ref.watch(todoListProvider);

    // We use the LayoutBuilder widget, that will rebuild itself when the available
    // space (provided by the parent widget in the form of constraints) changes.
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 640) {
          // Small screen layout, showing one single column in a ListView
          return ListView.separated(
            itemCount: todoList.length,
            itemBuilder: (context, index) {
              return TodoItemViewer(todoList[index]);
            },
            separatorBuilder: (context, index) => SizedBox(height: 20),
          );
        } else {
          // Larger screen layout, showing a grid with two or more columns
          return GridView.builder(
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount:
                  constraints.maxWidth ~/ 320, // We start with at least two columns, 640 pixels or more
              crossAxisSpacing: 20,
              mainAxisSpacing: 20,
              mainAxisExtent: 110,
            ),
            itemCount: todoList.length,
            itemBuilder: (context, index) {
              return TodoItemViewer(todoList[index]);
            },
          );
        }
      },
    );
  }
}
