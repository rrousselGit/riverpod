// dart format off

import 'dart:async';

import 'package:riverpod/riverpod.dart';

/* SNIPPET START */
final provider = StreamProvider<int>((ref) {
  final controller = StreamController<int>();

  // {@template onDispose}
  // 状态被销毁时，关闭 `StreamController`。
  // {@endtemplate}
  ref.onDispose(controller.close);

  // {@template todo}
  // TO-DO：向 `StreamController` 推送一些值
  // {@endtemplate}
  return controller.stream;
});
/* SNIPPET END */
