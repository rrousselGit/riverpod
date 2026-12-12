// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning, todo
// Offsets for "convert_to_statefulHookWidget":
// 15: «class ConsumerStateful extends ConsumerStatefulWidget {»
// 16:   const ConsumerStateful({super.key});
// ```
// import '../../../test_annotation.dart';
//
// - class ConsumerStateful extends ConsumerStatefulWidget {
// -   const ConsumerStateful({super.key});
// -
// -   @override
// -   ConsumerState<ConsumerStateful> createState() => _ConsumerStatefulState();
// - }
// -
// - class _ConsumerStatefulState extends ConsumerState<ConsumerStateful> {
// + class ConsumerStateful extends StatefulHookWidget {
// +   const ConsumerStateful({super.key});
// +
// +   @override
// +   State<ConsumerStateful> createState() => _ConsumerStatefulState();
// + }
// +
// + class _ConsumerStatefulState extends State<ConsumerStateful> {
//   @override
//   Widget build(BuildContext context) {
// ```
@TestFor.convert_to_consumerStatefulWidget
@TestFor.convert_to_statefulWidget
@TestFor.convert_to_statefulHookConsumerWidget
@TestFor.convert_to_statefulHookWidget
library;

import 'package:flutter/widgets.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
// Imported up front so that the goldens do not show the assists adding it.
// ignore: unused_import
import 'package:flutter_hooks/flutter_hooks.dart';

import '../../../test_annotation.dart';

class ConsumerStateful extends StatefulHookWidget {
  const ConsumerStateful({super.key});

  @override
  State<ConsumerStateful> createState() => _ConsumerStatefulState();
}

class _ConsumerStatefulState extends State<ConsumerStateful> {
  @override
  Widget build(BuildContext context) {
    return const Placeholder();
  }
}
