// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning, todo
// Offsets for "convert_to_statefulHookConsumerWidget":
// 15: «class HookConsumer extends HookConsumerWidget {»
// 16:   const HookConsumer({super.key});
// ```
// import '../../../test_annotation.dart';
//
// - class HookConsumer extends HookConsumerWidget {
// -   const HookConsumer({super.key});
// -
// -   @override
// -   Widget build(
// -     BuildContext context,
// -     WidgetRef ref,
// -   ) {
// + class HookConsumer extends StatefulHookConsumerWidget {
// +   const HookConsumer({super.key});
// +
// +   @override
// +   ConsumerState<HookConsumer> createState() => _HookConsumerState();
// + }
// +
// + class _HookConsumerState extends ConsumerState<HookConsumer> {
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

class HookConsumer extends StatefulHookConsumerWidget {
  const HookConsumer({super.key});

  @override
  ConsumerState<HookConsumer> createState() => _HookConsumerState();
}

class _HookConsumerState extends ConsumerState<HookConsumer> {
  @override
  Widget build(BuildContext context) {
    return const Placeholder();
  }
}
