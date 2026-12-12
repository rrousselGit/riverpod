@TestFor.convert_to_consumerWidget
@TestFor.convert_to_consumerStatefulWidget
library;

import 'package:flutter/widgets.dart';
// Imported up front so that the goldens do not show the assists adding it.
// ignore: unused_import
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../test_annotation.dart';

// A State can extend a subclass of State.
abstract class BaseState<WidgetT extends StatefulWidget>
    extends State<WidgetT> {}

class WithBaseState extends StatefulWidget {
  const WithBaseState({super.key});

  @override
  State<WithBaseState> createState() => _WithBaseStateState();
}

class _WithBaseStateState extends BaseState<WithBaseState> {
  @override
  Widget build(BuildContext context) {
    return const Text('base state');
  }
}
