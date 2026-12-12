@TestFor.convert_to_consumerStatefulWidget
@TestFor.convert_to_statefulWidget
@TestFor.convert_to_statefulHookConsumerWidget
@TestFor.convert_to_statefulHookWidget
library;

import 'package:flutter/widgets.dart';
// Imported up front so that the goldens do not show the assists adding it.
// ignore: unused_import
import 'package:hooks_riverpod/hooks_riverpod.dart';
// Imported up front so that the goldens do not show the assists adding it.
// ignore: unused_import
import 'package:flutter_hooks/flutter_hooks.dart';

import '../../../test_annotation.dart';

class StatelessWithField extends StatelessWidget {
  const StatelessWithField({
    super.key,
    required this.field,
  });

  final int field;
  static final int staticField = 42;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text('$field'),
        Text('$staticField'),
      ],
    );
  }
}
