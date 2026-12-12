@TestFor.convert_to_hookWidget
@TestFor.convert_to_hookConsumerWidget
@TestFor.convert_to_consumerWidget
@TestFor.convert_to_statelessWidget
library;

import 'package:flutter/widgets.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

import '../../test_annotation.dart';
class StatefulWithStaticMember extends StatefulWidget {
  const StatefulWithStaticMember({super.key});

  @override
  State<StatefulWithStaticMember> createState() =>
      _StatefulWithStaticMemberState();
}

class _StatefulWithStaticMemberState extends State<StatefulWithStaticMember> {
  // Deleted with the constructor, so its reference to the State stays.
  _StatefulWithStaticMemberState()
    : initial = _StatefulWithStaticMemberState.value;

  final int initial;

  static const value = 42;

  static int twice() => value * 2;

  @override
  Widget build(BuildContext context) {
    return Text('$value ${_StatefulWithStaticMemberState.twice()}');
  }
}

int readStatic() => _StatefulWithStaticMemberState.value;

class StatefulWithStaticEdgeCases extends StatefulWidget {
  const StatefulWithStaticEdgeCases({super.key});

  static int first() => 1;

  int get size => 1;

  @override
  State<StatefulWithStaticEdgeCases> createState() {
    // Deleted with createState, so its reference to the State stays.
    _StatefulWithStaticEdgeCasesState.counter++;
    return _StatefulWithStaticEdgeCasesState();
  }
}

// Between the widget and its State, so it moves after the widget.
int readCounter() =>
    _StatefulWithStaticEdgeCasesState.counter +
    _StatefulWithStaticEdgeCasesState.sizeOf(
      const StatefulWithStaticEdgeCases(),
    );

@Deprecated(_StatefulWithStaticEdgeCasesState.reason) // Deleted with the State.
class _StatefulWithStaticEdgeCasesState
    extends State<StatefulWithStaticEdgeCases> {
  _StatefulWithStaticEdgeCasesState() {
    _StatefulWithStaticEdgeCasesState.counter = 1;
  }

  // Assigned by the constructor, but static, so it moves.
  static int counter = 0;

  static const reason = 'unused';

  // One declaration with two variables, moved once.
  static final a = StatefulWithStaticEdgeCases.first(),
      b = StatefulWithStaticEdgeCases.first();

  // Reads another widget, so its receiver is kept.
  static int sizeOf(StatefulWithStaticEdgeCases other) => other.size;

  @override
  Widget build(
    BuildContext context, [
    // Replaced with the parameters, so its reference to the State stays.
    String label = _StatefulWithStaticEdgeCasesState.reason,
  ]) => Text('$counter $a $b');
}
