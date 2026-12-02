// dart format off
// ignore_for_file: use_key_in_widget_constructors, omit_local_variable_types

/* SNIPPET START */

import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

// {@template helloWorld}
// 我们创建一个“提供者程序”，它会存储一个值（这里是 "Hello world"）。
// 用了提供者程序，就可以模拟或覆盖它对外提供的值。
// {@endtemplate}
final helloWorldProvider = Provider((_) => 'Hello world');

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

// {@template HookConsumerWidget}
// 继承 Riverpod 提供的 `HookConsumerWidget`，而不是 `HookWidget`
// {@endtemplate}
class MyApp extends HookConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // 我们可以在 `HookConsumerWidget` 中使用 hooks
    final counter = useState(0);

    final String value = ref.watch(helloWorldProvider);

    return MaterialApp(
      home: Scaffold(
        appBar: AppBar(title: const Text('Example')),
        body: Center(
          child: Text('$value ${counter.value}'),
        ),
      ),
    );
  }
}
