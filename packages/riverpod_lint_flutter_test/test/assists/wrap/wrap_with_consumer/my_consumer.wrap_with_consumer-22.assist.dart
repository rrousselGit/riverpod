// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning, todo
// Offsets for "wrap_with_consumer":
// 21:       onPressed: () => onSaved?.call(),
// 22:       child: «const Placeholder»(),
// 23:     );
// ```
//     return ElevatedButton(
//       onPressed: () => onSaved?.call(),
// -       child: const Placeholder(),
// +       child: Consumer(builder: (context, ref, child) { return const Placeholder(); },),
//     );
//   }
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
    return ElevatedButton(
      onPressed: () => onSaved?.call(),
      child: Consumer(
        builder: (context, ref, child) {
          return const Placeholder();
        },
      ),
    );
  }
}
