// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning, todo
// Offsets for "convert_to_statefulHookConsumerWidget":
// 17: «class StatelessWithField extends StatelessWidget {»
// 18:   const StatelessWithField({
// ```
// import '../../../test_annotation.dart';
//
// - class StatelessWithField extends StatelessWidget {
// -   const StatelessWithField({
// -     super.key,
// -     required this.field,
// -   });
// -
// -   final int field;
// -   static final int staticField = 42;
// -
// -   @override
// -   Widget build(BuildContext context) {
// -     return Column(
// -       children: [
// -         Text('$field'),
// -         Text('$staticField'),
// + class StatelessWithField extends StatefulHookConsumerWidget {
// +   const StatelessWithField({
// +     super.key,
// +     required this.field,
// +   });
// +
// +   final int field;
// +   static final int staticField = 42;
// +
// +   @override
// +   ConsumerState<StatelessWithField> createState() => _StatelessWithFieldState();
// + }
// +
// + class _StatelessWithFieldState extends ConsumerState<StatelessWithField> {
// + @override
// +   Widget build(BuildContext context) {
// +     return Column(
// +       children: [
// +         Text('${widget.field}'),
// +         Text('${StatelessWithField.staticField}'),
//       ],
//     );
// ```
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

class StatelessWithField extends StatefulHookConsumerWidget {
  const StatelessWithField({super.key, required this.field});

  final int field;
  static final int staticField = 42;

  @override
  ConsumerState<StatelessWithField> createState() => _StatelessWithFieldState();
}

class _StatelessWithFieldState extends ConsumerState<StatelessWithField> {
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text('${widget.field}'),
        Text('${StatelessWithField.staticField}'),
      ],
    );
  }
}
