// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning, todo
// Offsets for "wrap_with_provider_scope":
// 19:         const SizedBox.shrink(),
// 20:         «material.Placeholder»(),
// 21:         new Placeholder(),
// ```
//       children: [
//         const SizedBox.shrink(),
// -         material.Placeholder(),
// +         ProviderScope(child: material.Placeholder(),),
//         new Placeholder(),
//       ],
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
    return Column(
      children: [
        const SizedBox.shrink(),
        ProviderScope(child: material.Placeholder()),
        new Placeholder(),
      ],
    );
  }
}
