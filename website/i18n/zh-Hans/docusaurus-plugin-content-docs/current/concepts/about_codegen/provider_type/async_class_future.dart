// ignore_for_file: unnecessary_async

import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'async_class_future.g.dart';

/* SNIPPET START */
@riverpod
class Example extends _$Example {
  @override
  Future<String> build() async {
    return Future.value('foo');
  }

  // 在这里添加突变状态的方法
}
