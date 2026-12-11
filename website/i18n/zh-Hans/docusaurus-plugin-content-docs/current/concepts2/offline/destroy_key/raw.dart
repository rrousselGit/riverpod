// dart format off
// ignore_for_file: unnecessary_async

import 'dart:convert';

import 'package:flutter_riverpod/experimental/persist.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../storage/codegen.dart';

Future<List<Todo>> fetchTodosFromServer() async => [];

class Todo {
  Todo({required this.task});
  final String task;
}

final todoListProvider = AsyncNotifierProvider<TodoList, List<Todo>>(
  TodoList.new,
);

/* SNIPPET START */
class TodoList extends AsyncNotifier<List<Todo>> {
  @override
  Future<List<Todo>> build() async {
    persist(
      ref.watch(storageProvider.future),
      // 可以选择传入一个 `destroyKey`。当新版本应用发布时，
      // 如果 `destroyKey` 不同，旧的持久化状态会被删除，
      // 并创建一个全新的状态。
      // highlight-next-line
      options: const StorageOptions(destroyKey: '1.0'),
      // 照常持久化
      key: 'todo_list',
      encode:
          (todos) => jsonEncode(
            todos.map((todo) => {'task': todo.task}).toList(),
          ),
      decode:
          (json) =>
              (jsonDecode(json) as List<Object?>)
                  .map(
                    (todo) => Todo(
                      task: (todo! as Map<String, Object?>)['task']! as String,
                    ),
                  )
                  .toList(),
    );

    return fetchTodosFromServer();
  }
}
