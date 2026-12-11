// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning, todo
// Offsets for "wrap_with_provider_scope":
// 45:   Widget build(BuildContext context) {
// 46:     return «Column»(
// 47:       children: [
// ```
//   @override
//   Widget build(BuildContext context) {
// -     return Column(
// -       children: [
// -         const SizedBox.shrink(),
// -         material.Placeholder(),
// -         new Placeholder(),
// -       ],
// -     );
// +     return ProviderScope(child: Column(
// +       children: [
// +         const SizedBox.shrink(),
// +         material.Placeholder(),
// +         new Placeholder(),
// +       ],
// +     ),);
//   }
// }
// ```
@TestFor.wrap_with_provider_scope
library;

import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:material_ui/material_ui.dart' as material;

import '../../test_annotation.dart';

class MyWidget extends StatelessWidget {
  const MyWidget({super.key});

  @override
  Widget build(BuildContext context) {
    Map();

    return Scaffold(body: Container());
  }
}

// Regression test for https://github.com/rrousselGit/riverpod/discussions/2168#discussioncomment-4957220
class MyConsumer extends ConsumerWidget {
  const MyConsumer({super.key, this.onSaved});

  final VoidCallback? onSaved;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ElevatedButton(
      onPressed: () => onSaved?.call(),
      child: const Placeholder(),
    );
  }
}

class NamedAndPrefixed extends StatelessWidget {
  const NamedAndPrefixed({super.key});

  @override
  Widget build(BuildContext context) {
    return ProviderScope(
      child: Column(
        children: [
          const SizedBox.shrink(),
          material.Placeholder(),
          new Placeholder(),
        ],
      ),
    );
  }
}

// Regression test for https://github.com/rrousselGit/riverpod/discussions/2168#discussioncomment-4957220
final provider = Provider((ref) {
  final VoidCallback? onSaved = null;
  onSaved?.call();
});
