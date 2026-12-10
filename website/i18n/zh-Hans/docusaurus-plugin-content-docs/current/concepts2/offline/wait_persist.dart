// dart format off

import 'package:flutter_riverpod/experimental/persist.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:riverpod_annotation/experimental/json_persist.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'storage/codegen.dart';

part 'wait_persist.g.dart';
part 'wait_persist.freezed.dart';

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

@riverpod
@JsonPersist()
class TodoList extends _$TodoList {
  /* SNIPPET START */
  @override
  Future<List<Todo>> build() async {
    // 等待解码完成
    await persist(
      ref.watch(storageProvider.future),
      // ...
    ).future;

    // 如果解码出了状态，就用它初始化提供者程序；
    // 否则提供一个默认值。
    return state.value ?? <Todo>[];
  }
  /* SNIPPET END */
}
