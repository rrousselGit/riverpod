// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning, todo
// Offsets for "convert_to_statefulHookConsumerWidget":
// 17: «class Stateful extends StatefulWidget {»
// 18:   const Stateful({super.key});
// ```
// import '../../../test_annotation.dart';
//
// - class Stateful extends StatefulWidget {
// -   const Stateful({super.key});
// -
// -   @override
// -   State<Stateful> createState() => _StatefulState();
// - }
// -
// - class _StatefulState extends State<Stateful> {
// + class Stateful extends StatefulHookConsumerWidget {
// +   const Stateful({super.key});
// +
// +   @override
// +   ConsumerState<Stateful> createState() => _StatefulState();
// + }
// +
// + class _StatefulState extends ConsumerState<Stateful> {
//   /// Hello world
//   @override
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

class Stateful extends StatefulHookConsumerWidget {
  const Stateful({super.key});

  @override
  ConsumerState<Stateful> createState() => _StatefulState();
}

class _StatefulState extends ConsumerState<Stateful> {
  /// Hello world
  @override
  Widget build(BuildContext context) {
    // Some comments
    return const Placeholder();
  }
}
