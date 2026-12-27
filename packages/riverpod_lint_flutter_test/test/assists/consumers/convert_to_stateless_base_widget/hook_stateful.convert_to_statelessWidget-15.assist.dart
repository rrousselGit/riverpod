// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning, todo
// Offsets for "convert_to_statelessWidget":
// 15: «class HookStateful extends StatefulHookWidget {»
// 16:   const HookStateful({super.key});
// ```
// import '../../../test_annotation.dart';
//
// - class HookStateful extends StatefulHookWidget {
// -   const HookStateful({super.key});
// -
// -   @override
// -   State<HookStateful> createState() => HookStatefulState();
// - }
// -
// - class HookStatefulState extends State<HookStateful> {
// + class HookStateful extends StatelessWidget {
// +   const HookStateful({super.key});
// +
// +
//   @override
//   Widget build(BuildContext context) {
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
import 'package:flutter_hooks/flutter_hooks.dart';

import '../../../test_annotation.dart';

class HookStateful extends StatelessWidget {
  const HookStateful({super.key});

  @override
  Widget build(BuildContext context) {
    return const Placeholder();
  }
}
