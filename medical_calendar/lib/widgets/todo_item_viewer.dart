import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:medical_calendar/providers.dart';

import '../models/todo_item.dart';
import '../pages/edit_todo_item_page.dart';

class TodoItemViewer extends ConsumerWidget {
  final TodoItem item;
  final bool editable; // This determines if the item is clickable for editing

  const TodoItemViewer(this.item, {super.key, this.editable = true});

  Widget _buildInnerView(BuildContext context, ColorScheme scheme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          item.title,
          style: Theme.of(context).textTheme.headlineSmall!.copyWith(color: scheme.onPrimaryContainer),
        ),
        Text(
          item.description ?? 'No description',
          style: TextStyle(color: scheme.onPrimaryContainer),
          maxLines: 3,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: scheme.primaryContainer,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: scheme.onPrimaryContainer, width: 2),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Checkbox(
            value: item.done,
            onChanged: (editable)
                ? (checked) {
                    final todoList = ref.read(todoListProvider.notifier);
                    todoList.setTodoDone(item.id, checked ?? false);
                  }
                : null,
          ),
          SizedBox(width: 20),
          Expanded(
            child: (editable)
                ? MouseRegion(
                    cursor: SystemMouseCursors.click,
                    child: GestureDetector(
                      onTap: () {
                        Navigator.of(
                          context,
                        ).push(MaterialPageRoute(builder: (context) => EditTodoItemPage(item.id)));
                      },
                      child: _buildInnerView(context, scheme),
                    ),
                  )
                : _buildInnerView(context, scheme),
          ),
        ],
      ),
    );
  }
}
