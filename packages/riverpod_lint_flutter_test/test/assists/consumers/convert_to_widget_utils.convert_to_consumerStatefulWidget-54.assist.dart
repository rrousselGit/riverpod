// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning, todo
// Offsets for "convert_to_consumerStatefulWidget":
// 54: «class WithBaseState extends StatefulWidget {»
// 55:   const WithBaseState({super.key});
// ```
//     extends State<WidgetT> {}
//
// - class WithBaseState extends StatefulWidget {
// -   const WithBaseState({super.key});
// -
// -   @override
// -   State<WithBaseState> createState() => _WithBaseStateState();
// - }
// -
// - class _WithBaseStateState extends BaseState<WithBaseState> {
// + class WithBaseState extends ConsumerStatefulWidget {
// +   const WithBaseState({super.key});
// +
// +   @override
// +   ConsumerState<WithBaseState> createState() => _WithBaseStateState();
// + }
// +
// + class _WithBaseStateState extends ConsumerState<WithBaseState> {
//   @override
//   Widget build(BuildContext context) {
// ```
@TestFor.convert_to_consumerWidget
@TestFor.convert_to_consumerStatefulWidget
library;

import 'package:flutter/widgets.dart';
// Imported up front so that the goldens do not show the assists adding it.
// ignore: unused_import
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../test_annotation.dart';

// A State that does not say which widget it is for is not picked.
class UntypedState extends State {
  @override
  Widget build(BuildContext context) {
    return const Text('untyped');
  }
}

// The State of a widget is found by its type argument, not by its position
// or name.
class First extends StatefulWidget {
  const First({super.key});

  @override
  State<First> createState() => _SecondState();
}

class Second extends StatefulWidget {
  const Second({super.key});

  @override
  State<Second> createState() => _FirstState();
}

class _FirstState extends State<Second> {
  @override
  Widget build(BuildContext context) {
    return const Text('second');
  }
}

class _SecondState extends State<First> {
  @override
  Widget build(BuildContext context) {
    return const Text('first');
  }
}

// A State can extend a subclass of State.
abstract class BaseState<WidgetT extends StatefulWidget>
    extends State<WidgetT> {}

class WithBaseState extends ConsumerStatefulWidget {
  const WithBaseState({super.key});

  @override
  ConsumerState<WithBaseState> createState() => _WithBaseStateState();
}

class _WithBaseStateState extends ConsumerState<WithBaseState> {
  @override
  Widget build(BuildContext context) {
    return const Text('base state');
  }
}
