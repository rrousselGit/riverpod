// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning, todo
// Offsets for "convert_to_statefulHookWidget":
// 15: «class HookConsumerStateful extends StatefulHookConsumerWidget {»
// 16:   const HookConsumerStateful({super.key});
// ```
// import '../../../test_annotation.dart';
//
// - class HookConsumerStateful extends StatefulHookConsumerWidget {
// -   const HookConsumerStateful({super.key});
// -
// -   @override
// -   ConsumerState<HookConsumerStateful> createState() =>
// -       _HookConsumerStatefulState();
// - }
// -
// - class _HookConsumerStatefulState extends ConsumerState<HookConsumerStateful> {
// + class HookConsumerStateful extends StatefulHookWidget {
// +   const HookConsumerStateful({super.key});
// +
// +   @override
// +   State<HookConsumerStateful> createState() =>
// +       _HookConsumerStatefulState();
// + }
// +
// + class _HookConsumerStatefulState extends State<HookConsumerStateful> {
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

class HookConsumerStateful extends StatefulHookWidget {
  const HookConsumerStateful({super.key});

  @override
  State<HookConsumerStateful> createState() => _HookConsumerStatefulState();
}

class _HookConsumerStatefulState extends State<HookConsumerStateful> {
  @override
  Widget build(BuildContext context) {
    return const Placeholder();
  }
}
