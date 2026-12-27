// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning, todo
// Offsets for "wrap_with_consumer":
// 22:   Widget build(BuildContext context) {
// 23:     return «Column»(
// 24:       children: [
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

// Imported up front so that the goldens do not show the assists adding it.
// ignore: unused_import
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../test_annotation.dart';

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
