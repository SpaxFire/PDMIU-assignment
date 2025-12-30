import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers.dart';

class TodoItemCountWidget extends ConsumerWidget {
  const TodoItemCountWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    debugPrint('Building TodoItemCountWidget');

    final todoCount = ref.watch(todoCountProvider);

    return Text("Showing $todoCount to-do items");
  }
}
