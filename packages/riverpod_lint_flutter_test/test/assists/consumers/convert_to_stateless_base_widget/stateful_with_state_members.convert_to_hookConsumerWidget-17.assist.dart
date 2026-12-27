// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning, todo
// Offsets for "convert_to_hookConsumerWidget":
// 17: «class StatefulWithStateMembers extends StatefulWidget {»
// 18:   // Not const, as the State has a mutable field, which moves to the widget.
// ```
// import '../../../test_annotation.dart';
//
// - class StatefulWithStateMembers extends StatefulWidget {
// -   // Not const, as the State has a mutable field, which moves to the widget.
// -   // ignore: prefer_const_constructors_in_immutables
// -   StatefulWithStateMembers({super.key, required this.field});
// -
// -   final int field;
// -
// -   @override
// -   State<StatefulWithStateMembers> createState() =>
// -       _StatefulWithStateMembersState(0);
// - }
// -
// - class _StatefulWithStateMembersState extends State<StatefulWithStateMembers> {
// -   _StatefulWithStateMembersState(this.formal) : initialized = 1 {
// -     assigned = 2;
// -   }
// -
// -   final int formal;
// -   final int initialized;
// -   late final int assigned;
// -   final int moved = 3;
// -   int mutable = 4;
// -
// -   @override
// -   void initState() {
// -     super.initState();
// -   }
// -
// -   @override
// -   void didChangeDependencies() => super.didChangeDependencies();
// -
// -   @override
// -   void didUpdateWidget(StatefulWithStateMembers oldWidget) =>
// -       super.didUpdateWidget(oldWidget);
// -
// -   // Changes what super receives, so it moves.
// -   @override
// -   void debugFillProperties(properties) =>
// -       super.debugFillProperties(properties..emptyBodyDescription = 'empty');
// -
// -   int sum() => moved + mutable + widget.field;
// -
// -   // Empty, but not an override, so it moves.
// -   void onTap() {}
// -
// -   @override
// -   Widget build(BuildContext context) {
// + class StatefulWithStateMembers extends HookConsumerWidget {
// +   // Not const, as the State has a mutable field, which moves to the widget.
// +   // ignore: prefer_const_constructors_in_immutables
// +   StatefulWithStateMembers({super.key, required this.field});
// +
// +   final int field;
// +
// +
// +   final int moved = 3;
// +   int mutable = 4;
// +
// +   // Changes what super receives, so it moves.
// +   @override
// +   void debugFillProperties(properties) =>
// +       super.debugFillProperties(properties..emptyBodyDescription = 'empty');
// +
// +   int sum() => moved + mutable + field;
// +
// +   // Empty, but not an override, so it moves.
// +   void onTap() {}
// +
// +   @override
// +   Widget build(BuildContext context, WidgetRef ref) {
//     return GestureDetector(onTap: onTap, child: Text('${sum()}'));
//   }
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

class StatefulWithStateMembers extends HookConsumerWidget {
  // Not const, as the State has a mutable field, which moves to the widget.
  // ignore: prefer_const_constructors_in_immutables
  StatefulWithStateMembers({super.key, required this.field});

  final int field;

  final int moved = 3;
  int mutable = 4;

  // Changes what super receives, so it moves.
  @override
  void debugFillProperties(properties) =>
      super.debugFillProperties(properties..emptyBodyDescription = 'empty');

  int sum() => moved + mutable + field;

  // Empty, but not an override, so it moves.
  void onTap() {}

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return GestureDetector(onTap: onTap, child: Text('${sum()}'));
  }
}
