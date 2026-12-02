// dart format off

import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'codegen.g.dart';

@riverpod
int other(Ref ref) => 0;

/* SNIPPET START */
@riverpod
Stream<int> example(Ref ref) {
  final controller = StreamController<int>();

  // {@template onDispose}
  // 状态被销毁时，关闭 `StreamController`。
  // {@endtemplate}
  ref.onDispose(controller.close);

  // {@template todo}
  // TO-DO：向 `StreamController` 推送一些值
  // {@endtemplate}
  return controller.stream;
}
/* SNIPPET END */
