// dart format off
// ignore_for_file: unnecessary_async, avoid_dynamic_calls

import 'package:flutter_riverpod/experimental/persist.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../storage/codegen.dart';

Future<List<Todo>> fetchTodosFromServer() async => [];

/* SNIPPET START */
class Todo {
  Todo({required this.task});
  final String task;
}

final todoListProvider = AsyncNotifierProvider<TodoList, List<Todo>>(
  TodoList.new,
);

class TodoList extends AsyncNotifier<List<Todo>> {
  @override
  Future<List<Todo>> build() async {
    persist(
      // 传入之前创建的 `Storage`。
      // 不要对它使用 `await`，Riverpod 会替你处理。
      ref.watch(storageProvider.future),
      // 该状态的唯一标识符。
      // 如果提供者程序接收参数，
      // 记得把参数也编码进 key 中。
      key: 'todo_list',
      // 对状态进行编码/解码。这里使用的是基础的 JSON 编码。
      // 只要 `Storage` 支持，可以使用任意编码方式。
      encode: (todos) => todos.map((todo) => {'task': todo.task}).toList(),
      decode:
          (json) =>
              (json as List)
                  .map((todo) => Todo(task: todo['task'] as String))
                  .toList(),
    );

    // 无论是否恢复了状态，
    // 都从服务器获取待办事项列表。
    return fetchTodosFromServer();
  }
}
