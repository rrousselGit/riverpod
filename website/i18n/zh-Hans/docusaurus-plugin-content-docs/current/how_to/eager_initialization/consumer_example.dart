// ignore_for_file: use_key_in_widget_constructors

import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

final myProvider = Provider<int>((ref) => 0);

/* SNIPPET START */
void main() {
  runApp(ProviderScope(child: MyApp()));
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return const _EagerInitialization(
      // {@template render}
      // TODO: 在这里渲染你的应用
      // {@endtemplate}
      child: MaterialApp(),
    );
  }
}

class _EagerInitialization extends ConsumerWidget {
  const _EagerInitialization({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // {@template watch}
    // 通过观察提供者程序来预先初始化它们。
    // 使用 `watch` 后，提供者程序会保持存活，不会被释放。
    // {@endtemplate}
    ref.watch(myProvider);
    return child;
  }
}
/* SNIPPET END */
