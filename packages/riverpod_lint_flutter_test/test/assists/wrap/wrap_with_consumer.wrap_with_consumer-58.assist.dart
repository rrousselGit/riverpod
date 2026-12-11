// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning, todo
// Offsets for "wrap_with_consumer":
// 57:   Widget build(BuildContext context) {
// 58:     return «Column»(
// 59:       children: [
// ```
//   @override
//   Widget build(BuildContext context) {
// -     return Column(
// -       children: [
// -         const SizedBox.shrink(),
// -         new Placeholder(),
// -         // Not offered on the type argument, only on the creation of Generic
// -         const Generic<Text>(),
// -       ],
// -     );
// +     return Consumer(builder: (context, ref, child) { return Column(
// +       children: [
// +         const SizedBox.shrink(),
// +         new Placeholder(),
// +         // Not offered on the type argument, only on the creation of Generic
// +         const Generic<Text>(),
// +       ],
// +     ); },);
//   }
// }
// ```
@TestFor.wrap_with_consumer
library;

import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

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

// Regression test for https://github.com/rrousselGit/riverpod/discussions/2168#discussioncomment-4957220
final provider = Provider((ref) {
  final VoidCallback? onSaved = null;
  onSaved?.call();
});

class Generic<T> extends StatelessWidget {
  const Generic({super.key});

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}

class NamedAndTypeArguments extends StatelessWidget {
  const NamedAndTypeArguments({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer(
      builder: (context, ref, child) {
        return Column(
          children: [
            const SizedBox.shrink(),
            new Placeholder(),
            // Not offered on the type argument, only on the creation of Generic
            const Generic<Text>(),
          ],
        );
      },
    );
  }
}
