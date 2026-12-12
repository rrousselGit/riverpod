// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning, todo
// Offsets for "wrap_with_provider_scope":
// 21:     return «Scaffold»(
// 22:       body: Container(),
// ```
//     Map();
//
// -     return Scaffold(
// -       body: Container(),
// -     );
// +     return ProviderScope(child: Scaffold(
// +       body: Container(),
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
// Imported up front so that the goldens do not show the assists adding it.
// ignore: unused_import
import 'package:material_ui/material_ui.dart' as material;

import '../../../test_annotation.dart';

class MyWidget extends StatelessWidget {
  const MyWidget({super.key});

  @override
  Widget build(BuildContext context) {
    Map();

    return ProviderScope(child: Scaffold(body: Container()));
  }
}
