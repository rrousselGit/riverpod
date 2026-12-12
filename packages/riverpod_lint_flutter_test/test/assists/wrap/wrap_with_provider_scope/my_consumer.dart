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
  const MyConsumer({
    super.key,
    this.onSaved,
  });

  final VoidCallback? onSaved;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ElevatedButton(
      onPressed: () => onSaved?.call(),
      child: const Placeholder(),
    );
  }
}
