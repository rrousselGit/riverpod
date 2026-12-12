// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning, todo
// Offsets for "convert_to_hookConsumerWidget":
// 17: «class StatefulWithStaticEdgeCases extends StatefulWidget {»
// 18:   const StatefulWithStaticEdgeCases({super.key});
// ```
// import '../../../test_annotation.dart';
//
// - class StatefulWithStaticEdgeCases extends StatefulWidget {
// -   const StatefulWithStaticEdgeCases({super.key});
// -
// -   static int first() => 1;
// -
// -   int get size => 1;
// -
// -   @override
// -   State<StatefulWithStaticEdgeCases> createState() {
// -     // Deleted with createState, so its reference to the State stays.
// -     _StatefulWithStaticEdgeCasesState.counter++;
// -     return _StatefulWithStaticEdgeCasesState();
// -   }
// - }
// -
// - // Between the widget and its State, so it moves after the widget.
// - int readCounter() =>
// -     _StatefulWithStaticEdgeCasesState.counter +
// -     _StatefulWithStaticEdgeCasesState.sizeOf(
// -       const StatefulWithStaticEdgeCases(),
// -     );
// -
// - @Deprecated(_StatefulWithStaticEdgeCasesState.reason) // Deleted with the State.
// - class _StatefulWithStaticEdgeCasesState
// -     extends State<StatefulWithStaticEdgeCases> {
// -   _StatefulWithStaticEdgeCasesState() {
// -     _StatefulWithStaticEdgeCasesState.counter = 1;
// -   }
// -
// -   // Assigned by the constructor, but static, so it moves.
// -   static int counter = 0;
// -
// -   static const reason = 'unused';
// -
// -   // One declaration with two variables, moved once.
// -   static final a = StatefulWithStaticEdgeCases.first(),
// -       b = StatefulWithStaticEdgeCases.first();
// -
// -   // Reads another widget, so its receiver is kept.
// -   static int sizeOf(StatefulWithStaticEdgeCases other) => other.size;
// -
// -   @override
// -   Widget build(
// -     BuildContext context, [
// -     // Replaced with the parameters, so its reference to the State stays.
// -     String label = _StatefulWithStaticEdgeCasesState.reason,
// -   ]) => Text('$counter $a $b');
// - }
// + class StatefulWithStaticEdgeCases extends HookConsumerWidget {
// +   const StatefulWithStaticEdgeCases({super.key});
// +
// +   static int first() => 1;
// +
// +   int get size => 1;
// +
// +
// +   // Assigned by the constructor, but static, so it moves.
// +   static int counter = 0;
// +
// +   static const reason = 'unused';
// +
// +   // One declaration with two variables, moved once.
// +   static final a = first(),
// +       b = first();
// +
// +   // Reads another widget, so its receiver is kept.
// +   static int sizeOf(StatefulWithStaticEdgeCases other) => other.size;
// +
// +   @override
// +   Widget build(BuildContext context, WidgetRef ref) => Text('$counter $a $b');
// + }
// +
// + // Between the widget and its State, so it moves after the widget.
// + int readCounter() =>
// +     StatefulWithStaticEdgeCases.counter +
// +     StatefulWithStaticEdgeCases.sizeOf(
// +       const StatefulWithStaticEdgeCases(),
// +     );
//
// ```
@TestFor.convert_to_hookWidget
@TestFor.convert_to_hookConsumerWidget
@TestFor.convert_to_consumerWidget
@TestFor.convert_to_statelessWidget
library;

import 'package:flutter/widgets.dart';
// Imported up front so that the goldens do not show the assists adding it.
// ignore: unused_import
import 'package:hooks_riverpod/hooks_riverpod.dart';
// Imported up front so that the goldens do not show the assists adding it.
// ignore: unused_import
import 'package:flutter_hooks/flutter_hooks.dart';

import '../../../test_annotation.dart';

class StatefulWithStaticEdgeCases extends HookConsumerWidget {
  const StatefulWithStaticEdgeCases({super.key});

  static int first() => 1;

  int get size => 1;

  // Assigned by the constructor, but static, so it moves.
  static int counter = 0;

  static const reason = 'unused';

  // One declaration with two variables, moved once.
  static final a = first(), b = first();

  // Reads another widget, so its receiver is kept.
  static int sizeOf(StatefulWithStaticEdgeCases other) => other.size;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Text('$counter $a $b');
}

// Between the widget and its State, so it moves after the widget.
int readCounter() =>
    StatefulWithStaticEdgeCases.counter +
    StatefulWithStaticEdgeCases.sizeOf(const StatefulWithStaticEdgeCases());
