// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning, todo
// Offsets for "convert_to_consumerStatefulWidget":
// 16: «class WithBaseState extends StatefulWidget {»
// 17:   const WithBaseState({super.key});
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

import '../../../test_annotation.dart';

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
