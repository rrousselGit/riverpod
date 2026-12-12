// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning, todo
// Offsets for "convert_to_statefulHookConsumerWidget":
// 15: «class MyConsumer extends ConsumerWidget {»
// 16:   const MyConsumer({super.key});
// ```
// import '../../../test_annotation.dart';
//
// - class MyConsumer extends ConsumerWidget {
// -   const MyConsumer({super.key});
// -
// -   @override
// -   Widget build(
// -     BuildContext context,
// -     WidgetRef ref,
// -   ) {
// + class MyConsumer extends StatefulHookConsumerWidget {
// +   const MyConsumer({super.key});
// +
// +   @override
// +   ConsumerState<MyConsumer> createState() => _MyConsumerState();
// + }
// +
// + class _MyConsumerState extends ConsumerState<MyConsumer> {
// + @override
// +   Widget build(
// +     BuildContext context) {
//     return const Placeholder();
//   }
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

class MyConsumer extends StatefulHookConsumerWidget {
  const MyConsumer({super.key});

  @override
  ConsumerState<MyConsumer> createState() => _MyConsumerState();
}

class _MyConsumerState extends ConsumerState<MyConsumer> {
  @override
  Widget build(BuildContext context) {
    return const Placeholder();
  }
}
