// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning, todo
// Offsets for "convert_to_statefulHookConsumerWidget":
// 15: «class Hook extends HookWidget {»
// 16:   const Hook({super.key});
// ```
// import '../../../test_annotation.dart';
//
// - class Hook extends HookWidget {
// -   const Hook({super.key});
// -
// -   @override
// + class Hook extends StatefulHookConsumerWidget {
// +   const Hook({super.key});
// +
// +   @override
// +   ConsumerState<Hook> createState() => _HookState();
// + }
// +
// + class _HookState extends ConsumerState<Hook> {
// @override
//   Widget build(BuildContext context) {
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
import 'package:flutter_hooks/flutter_hooks.dart';

import '../../../test_annotation.dart';

class Hook extends StatefulHookConsumerWidget {
  const Hook({super.key});

  @override
  ConsumerState<Hook> createState() => _HookState();
}

class _HookState extends ConsumerState<Hook> {
  @override
  Widget build(BuildContext context) {
    return const Placeholder();
  }
}
