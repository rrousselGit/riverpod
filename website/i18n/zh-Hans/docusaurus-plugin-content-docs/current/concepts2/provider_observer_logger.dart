// dart format off
// ignore_for_file: use_key_in_widget_constructors, avoid_print

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/* SNIPPET START */

// 一个基础的日志记录器，记录所有状态变化。
final class Logger extends ProviderObserver {
  @override
  void didUpdateProvider(
    ProviderObserverContext context,
    Object? previousValue,
    Object? newValue,
  ) {
    print('''
{
  "provider": "${context.provider}",
  "newValue": "$newValue",
  "mutation": "${context.mutation}"
}''');
  }
}

void main() {
  runApp(
    ProviderScope(
      // 将 `ProviderObserver` 传给 `ProviderScope`/`ProviderContainer` 来使用
      observers: [
        // 添加 `ProviderScope` 为整个项目启用 Riverpod
        // 把自定义的 `Logger` 添加到观察者列表中
        Logger(),
      ],
      child: const MyApp(),
    ),
  );
}

// 之后，照常实现一个 Flutter 应用
/* SNIPPET END */

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(home: Home());
  }
}

final counterProvider = NotifierProvider<Counter, int>(
  Counter.new,
  name: 'counter',
);

class Counter extends Notifier<int> {
  @override
  int build() => 0;

  void increment() => state++;
}

class Home extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final count = ref.watch(counterProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Counter example')),
      body: Center(
        child: Text('$count'),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => ref.read(counterProvider.notifier).increment(),
        child: const Icon(Icons.add),
      ),
    );
  }
}
