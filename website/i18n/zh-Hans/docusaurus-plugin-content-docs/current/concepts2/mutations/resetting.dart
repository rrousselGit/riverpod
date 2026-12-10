import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:riverpod/experimental/mutation.dart';

final addTodo = Mutation<Todo>();

class Todo {}

class ResetAddTodoButton extends ConsumerWidget {
  const ResetAddTodoButton({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    /* SNIPPET START */
    return ElevatedButton(
      onPressed: () {
        // 将突变重置为空闲状态。
        addTodo.reset(ref);
      },
      child: const Text('Reset mutation'),
    );
    /* SNIPPET END */
  }
}
