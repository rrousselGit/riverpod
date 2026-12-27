// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning, todo
// Offsets for "convert_to_hookConsumerWidget":
// 17: «class StatelessWithComma extends StatelessWidget {»
// 18:   const StatelessWithComma({super.key});
// ```
// import '../../../test_annotation.dart';
//
// - class StatelessWithComma extends StatelessWidget {
// -   const StatelessWithComma({super.key});
// -
// -   @override
// -   Widget build(
// -     BuildContext context,
// + class StatelessWithComma extends HookConsumerWidget {
// +   const StatelessWithComma({super.key});
// +
// +   @override
// +   Widget build(
// +     BuildContext context, WidgetRef ref,
//   ) {
//     return const Placeholder();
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

class StatelessWithComma extends HookConsumerWidget {
  const StatelessWithComma({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return const Placeholder();
  }
}
