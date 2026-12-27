// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning, todo
// Offsets for "wrap_with_provider_scope":
// 16:   Widget build(BuildContext context) {
// 17:     return «Column»(
// 18:       children: [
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

// Imported up front so that the goldens do not show the assists adding it.
// ignore: unused_import
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:material_ui/material_ui.dart' as material;

import '../../../test_annotation.dart';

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
