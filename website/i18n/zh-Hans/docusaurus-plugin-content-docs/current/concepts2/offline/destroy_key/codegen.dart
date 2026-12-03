// ignore_for_file: unnecessary_async

import 'package:flutter_riverpod/experimental/persist.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:riverpod_annotation/experimental/json_persist.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../storage/codegen.dart';

part 'codegen.g.dart';
part 'codegen.freezed.dart';

Future<List<Todo>> fetchTodosFromServer() async => [];

@freezed
abstract class Todo with _$Todo {
  const factory Todo({
    required String id,
    required String title,
    required bool completed,
  }) = _Todo;

  factory Todo.fromJson(Map<String, dynamic> json) => _$TodoFromJson(json);
}

/* SNIPPET START */
@riverpod
@JsonPersist()
class TodoList extends _$TodoList {
  @override
  Future<List<Todo>> build() async {
    persist(
      ref.watch(storageProvider.future),
      // 可以选择传入一个 `destroyKey`。当新版本应用发布时，
      // 如果 `destroyKey` 不同，旧的持久化状态会被删除，
      // 并创建一个全新的状态。
      // highlight-next-line
      options: const StorageOptions(destroyKey: '1.0'),
    );

    return fetchTodosFromServer();
  }
}
