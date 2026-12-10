// ignore_for_file: unnecessary_async

import 'package:flutter_riverpod/experimental/persist.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:riverpod_annotation/experimental/json_persist.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'storage/codegen.dart';

part 'json_persist.g.dart';
part 'json_persist.freezed.dart';

Future<List<Todo>> fetchTodosFromServer() async => [];

/* SNIPPET START */
// 使用 freezed 或 json_serializable 为对象生成 fromJson/toJson
@freezed
abstract class Todo with _$Todo {
  const factory Todo({required String task}) = _Todo;

  factory Todo.fromJson(Map<String, dynamic> json) => _$TodoFromJson(json);
}

@riverpod
// 指定 `@JsonPersist`，它会为通知者程序提供一个定制的 `persist` 方法
@JsonPersist()
class TodoList extends _$TodoList {
  @override
  Future<List<Todo>> build() async {
    persist(
      // 传入之前创建的 `Storage`。
      // 不要对它使用 `await`，Riverpod 会替你处理。
      ref.watch(storageProvider.future),
      // 无需指定 key/encode/decode 函数。
    );

    // 照常初始化通知者程序。
    return fetchTodosFromServer();
  }
}
