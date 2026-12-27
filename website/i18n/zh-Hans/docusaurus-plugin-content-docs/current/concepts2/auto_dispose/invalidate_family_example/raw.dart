// dart format off

import 'package:flutter_riverpod/flutter_riverpod.dart';

late WidgetRef ref;

/* SNIPPET START */
final provider = Provider.autoDispose.family<String, String>((ref, name) {
  return 'Hello $name';
});

// ...

void onTap() {
  // {@template invalidateAll}
  // 使该提供者程序所有可能的参数组合都失效。
  // {@endtemplate}
  ref.invalidate(provider);
  // {@template invalidate}
  // 只使某一个特定组合失效
  // {@endtemplate}
  ref.invalidate(provider('John'));
}
/* SNIPPET END */
