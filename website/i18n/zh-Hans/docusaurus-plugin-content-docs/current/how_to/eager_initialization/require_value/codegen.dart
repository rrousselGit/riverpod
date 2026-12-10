// ignore_for_file: use_key_in_widget_constructors

import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'codegen.g.dart';

/* SNIPPET START */
// {@template provider}
// 一个预先初始化的提供者程序。
// {@endtemplate}
@riverpod
Future<String> example(Ref ref) async => 'Hello world';

class MyConsumer extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final result = ref.watch(exampleProvider);

    // {@template note}
    /// 如果提供者程序已正确地预先初始化，
    /// 就可以直接通过 `requireValue` 读取数据。
    // {@endtemplate}
    return Text(result.requireValue);
  }
}
/* SNIPPET END */
