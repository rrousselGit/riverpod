import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:riverpod/experimental/mutation.dart';

final addTodo = Mutation<Todo>();

class Todo {
  Todo({required this.id, required this.title});
  final String id;
  final String title;
}

final todoNotifierProvider = NotifierProvider<TodoNotifier, Todo>(
  TodoNotifier.new,
);

class TodoNotifier extends Notifier<Todo> {
  @override
  Todo build() {
    return Todo(id: '', title: '');
  }

  Future<Todo> addTodo(String title) async {
    final todo = Todo(id: UniqueKey().toString(), title: title);
    state = todo;
    return todo;
  }
}

class AddTodoButton extends ConsumerWidget {
  const AddTodoButton({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    /* SNIPPET START */
    return ElevatedButton(
      onPressed: () {
        // 触发突变，并执行回调。
        // 在回调中读取的提供者程序会在突变执行期间
        // 一直保持存活。
        addTodo.run(ref, (tsx) async {
          final todoNotifier = tsx.get(todoNotifierProvider.notifier);

          // 通过通知者程序发起请求。
          final createdTodo = await todoNotifier.addTodo('Eat a cookie');

          // 返回创建好的 todo。这样 UI 就能显示
          // 该 todo 的相关信息，比如 ID、创建日期等。
          return createdTodo;
        });
      },
      child: const Text('Add todo'),
    );
    /* SNIPPET END */
  }
}
