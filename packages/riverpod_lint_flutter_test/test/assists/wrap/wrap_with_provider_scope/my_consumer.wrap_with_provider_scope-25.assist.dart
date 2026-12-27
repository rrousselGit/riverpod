// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning, todo
// Offsets for "wrap_with_provider_scope":
// 24:       onPressed: () => onSaved?.call(),
// 25:       child: «const Placeholder»(),
// 26:     );
// ```
//     return ElevatedButton(
//       onPressed: () => onSaved?.call(),
// -       child: const Placeholder(),
// +       child: ProviderScope(child: const Placeholder(),),
//     );
//   }
// ```
@TestFor.wrap_with_provider_scope
library;

import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';
// Imported up front so that the goldens do not show the assists adding it.
// ignore: unused_import
import 'package:material_ui/material_ui.dart' as material;

import '../../../test_annotation.dart';

// Regression test for https://github.com/rrousselGit/riverpod/discussions/2168#discussioncomment-4957220
class MyConsumer extends ConsumerWidget {
  const MyConsumer({super.key, this.onSaved});

  final VoidCallback? onSaved;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ElevatedButton(
      onPressed: () => onSaved?.call(),
      child: ProviderScope(child: const Placeholder()),
    );
  }
}
