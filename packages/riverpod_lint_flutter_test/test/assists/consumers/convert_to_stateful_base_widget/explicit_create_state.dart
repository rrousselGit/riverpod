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

class ExplicitCreateState extends StatefulWidget {
  const ExplicitCreateState({super.key});

  @override
  ExplicitCreateStateState createState() => ExplicitCreateStateState();
}

class ExplicitCreateStateState extends State<ExplicitCreateState> {
  @override
  Widget build(
    BuildContext context,
  ) {
    return const Placeholder();
  }
}
