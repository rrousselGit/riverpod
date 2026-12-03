// dart format off
// ignore_for_file: use_key_in_widget_constructors, omit_local_variable_types

/* SNIPPET START */

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'main.g.dart';

// {@template helloWorld}
// 我们创建一个“提供者程序”，它会存储一个值（这里是 "Hello world"）。
// 用了提供者程序，就可以模拟或覆盖它对外提供的值。
// {@endtemplate}
@riverpod
String helloWorld(Ref ref) {
  return 'Hello world';
}

void main() {
  runApp(
    // {@template ProviderScope}
    // 为了让 widget 能够读取提供者程序，
    // 我们需要用 `ProviderScope` widget 包裹整个应用。
    // 我们所有提供者程序的状态都会存储在这里。
    // {@endtemplate}
    ProviderScope(
      child: MyApp(),
    ),
  );
}

// {@template ConsumerWidget}
// 继承 Riverpod 提供的 `ConsumerWidget`，而不是 `StatelessWidget`
// {@endtemplate}
class MyApp extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final String value = ref.watch(helloWorldProvider);

    return MaterialApp(
      home: Scaffold(
        appBar: AppBar(title: const Text('Example')),
        body: Center(
          child: Text(value),
        ),
      ),
    );
  }
}
