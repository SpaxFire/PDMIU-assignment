import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/todo_item.dart';
import '../providers.dart';

// In order to manage the state of our text-editing widgets, we need to use
// a StatefulWidget. Since we also need to read providers, we use ConsumerStatefulWidget.
// This class works just like a normal StatefulWidget.
class EditTodoItemPage extends ConsumerStatefulWidget {
  final String itemId;

  const EditTodoItemPage(this.itemId, {super.key});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _EditTodoItemPageState();
}

// This is the actual state class for our EditTodoItemPage.
class _EditTodoItemPageState extends ConsumerState<EditTodoItemPage> {
  // The TextEditingController objects allow us to manage the text inside TextField widgets.
  // They need to be created in initState and disposed in dispose.
  TextEditingController? _titleController, _descriptionController;

  // This method is guaranteed to be called exactly once, when the state object is first created.
  @override
  void initState() {
    super.initState();

    final item = ref.read(todoItemProviderById(widget.itemId));

    _titleController = TextEditingController(text: item.title);
    _descriptionController = TextEditingController(text: item.description ?? '');
  }

  // This method is guaranteed to be called exactly once, when the state object is being disposed.
  @override
  void dispose() {
    _titleController?.dispose();
    _descriptionController?.dispose();
    super.dispose();
  }

  // This is the normal build method: we know that the controllers have been created
  // when this method is called.
  @override
  Widget build(BuildContext context) {
    debugPrint('Building EditTodoItemPage for itemId=${widget.itemId}');

    final title = ref.watch(todoItemProviderById(widget.itemId).select((item) => item.title));
    final done = ref.watch(todoItemProviderById(widget.itemId).select((item) => item.done));

    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Padding(
        padding: const EdgeInsets.all(10),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text("Title:"),
              TextField(
                controller:
                    _titleController, // The controller contains the initial title at first, then keeps the state of the currently input text
                onChanged: (newText) {
                  // This will be called every time the text changes
                  // and we use it to update the state of the to-do item in the provider
                  final item = ref.read(todoItemProviderById(widget.itemId));

                  ref
                      .read(todoListProvider.notifier)
                      .replaceTodo(TodoItem(item.id, newText, description: item.description, done: item.done));
                },
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              SizedBox(height: 20),
              const Text("Description:"),
              TextField(
                controller: _descriptionController,
                onChanged: (newDescription) {
                  final item = ref.read(todoItemProviderById(widget.itemId));

                  ref
                      .read(todoListProvider.notifier)
                      .replaceTodo(TodoItem(item.id, item.title, description: newDescription, done: item.done));
                },
                maxLines: 5,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  Text("Done:"),
                  Checkbox(
                    value: done,
                    onChanged: (checked) {
                      final todoList = ref.read(todoListProvider.notifier);
                      todoList.setTodoDone(widget.itemId, checked ?? false);
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
