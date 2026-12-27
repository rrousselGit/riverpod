// dart format off

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'codegen.g.dart';

late WidgetRef ref;

/* SNIPPET START */
@riverpod
String label(Ref ref, String userName) {
  return 'Hello $userName';
}

// ...

void onTap() {
  // {@template invalidateAll}
  // 使该提供者程序所有可能的参数组合都失效。
  // {@endtemplate}
  ref.invalidate(labelProvider);
  // {@template invalidate}
  // 只使某一个特定组合失效
  // {@endtemplate}
  ref.invalidate(labelProvider('John'));
}
/* SNIPPET END */
