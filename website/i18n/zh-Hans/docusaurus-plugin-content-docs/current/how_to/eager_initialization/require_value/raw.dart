// ignore_for_file: unnecessary_async, use_key_in_widget_constructors

import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/* SNIPPET START */
// {@template provider}
// 一个预先初始化的提供者程序。
// {@endtemplate}
final exampleProvider = FutureProvider<String>((ref) async => 'Hello world');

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
