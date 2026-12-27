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

// ignore: must_be_immutable
class StatelessWithAssignedFields extends StatelessWidget {
  StatelessWithAssignedFields({super.key, required int value})
    : initialized = value {
    assigned = value;
    // ignore: unnecessary_this
    this.assignedThroughThis = value;
    final self = this;
    self.assignedThroughPrefix = value;
    incremented++;
    ++preIncremented;
  }

  final int initialized;
  late final int assigned;
  late final int assignedThroughThis;
  late final int assignedThroughPrefix;
  int incremented = 0;
  int preIncremented = 0;

  @override
  Widget build(BuildContext context) {
    print(initialized);
    return Text('$notAssigned $lateNotAssigned');
  }

  // Not assigned by the constructor, so they belong to the state.
  final int notAssigned = 0;
  late final int lateNotAssigned;
}
