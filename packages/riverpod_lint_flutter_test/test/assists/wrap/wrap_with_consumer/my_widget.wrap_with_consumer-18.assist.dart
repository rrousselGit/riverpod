// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning, todo
// Offsets for "wrap_with_consumer":
// 18:     return «Scaffold»(
// 19:       body: Container(),
// ```
//     Map();
//
// -     return Scaffold(
// -       body: Container(),
// -     );
// +     return Consumer(builder: (context, ref, child) { return Scaffold(
// +       body: Container(),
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

class MyWidget extends StatelessWidget {
  const MyWidget({super.key});

  @override
  Widget build(BuildContext context) {
    Map();

    return Consumer(
      builder: (context, ref, child) {
        return Scaffold(body: Container());
      },
    );
  }
}
