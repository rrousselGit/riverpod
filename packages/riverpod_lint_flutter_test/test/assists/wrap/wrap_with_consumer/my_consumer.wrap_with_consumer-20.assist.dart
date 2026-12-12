// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning, todo
// Offsets for "wrap_with_consumer":
// 19:   Widget build(BuildContext context, WidgetRef ref) {
// 20:     return «ElevatedButton»(
// 21:       onPressed: () => onSaved?.call(),
// ```
//   @override
//   Widget build(BuildContext context, WidgetRef ref) {
// -     return ElevatedButton(
// -       onPressed: () => onSaved?.call(),
// -       child: const Placeholder(),
// -     );
// +     return Consumer(builder: (context, ref, child) { return ElevatedButton(
// +       onPressed: () => onSaved?.call(),
// +       child: const Placeholder(),
// +     ); },);
//   }
// }
// ```
@TestFor.wrap_with_consumer
library;

import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../test_annotation.dart';

// Regression test for https://github.com/rrousselGit/riverpod/discussions/2168#discussioncomment-4957220
class MyConsumer extends ConsumerWidget {
  const MyConsumer({super.key, this.onSaved});

  final VoidCallback? onSaved;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Consumer(
      builder: (context, ref, child) {
        return ElevatedButton(
          onPressed: () => onSaved?.call(),
          child: const Placeholder(),
        );
      },
    );
  }
}
