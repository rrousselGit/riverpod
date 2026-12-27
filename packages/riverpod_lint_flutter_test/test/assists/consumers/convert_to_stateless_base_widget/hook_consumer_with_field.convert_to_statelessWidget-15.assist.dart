// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning, todo
// Offsets for "convert_to_statelessWidget":
// 15: «class HookConsumerWithField extends HookConsumerWidget {»
// 16:   const HookConsumerWithField({
// ```
// import '../../../test_annotation.dart';
//
// - class HookConsumerWithField extends HookConsumerWidget {
// -   const HookConsumerWithField({
// -     super.key,
// -     required this.field,
// -   });
// -
// -   final int field;
// -   static final int staticField = 42;
// -
// -   @override
// -   Widget build(
// -     BuildContext context,
// -     WidgetRef ref,
// -   ) {
// + class HookConsumerWithField extends StatelessWidget {
// +   const HookConsumerWithField({
// +     super.key,
// +     required this.field,
// +   });
// +
// +   final int field;
// +   static final int staticField = 42;
// +
// +   @override
// +   Widget build(
// +     BuildContext context) {
//     return Column(
//       children: [
// ```
@TestFor.convert_to_hookWidget
@TestFor.convert_to_hookConsumerWidget
@TestFor.convert_to_consumerWidget
@TestFor.convert_to_statelessWidget
library;

import 'package:flutter/widgets.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
// Imported up front so that the goldens do not show the assists adding it.
// ignore: unused_import
import 'package:flutter_hooks/flutter_hooks.dart';

import '../../../test_annotation.dart';

class HookConsumerWithField extends StatelessWidget {
  const HookConsumerWithField({super.key, required this.field});

  final int field;
  static final int staticField = 42;

  @override
  Widget build(BuildContext context) {
    return Column(children: [Text('$field'), Text('$staticField')]);
  }
}
