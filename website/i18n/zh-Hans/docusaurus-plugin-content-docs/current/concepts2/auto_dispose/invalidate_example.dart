// ignore_for_file: use_key_in_widget_constructors

import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

// We can specify autoDispose to enable automatic state destruction.
final someProvider = Provider.autoDispose<int>((ref) {
  return 0;
});

/* SNIPPET START */
class MyWidget extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ElevatedButton(
      onPressed: () {
        // {@template invalidate}
        // 点击时销毁该提供者程序。
        // {@endtemplate}
        ref.invalidate(someProvider);
      },
      child: const Text('dispose a provider'),
    );
  }
}
