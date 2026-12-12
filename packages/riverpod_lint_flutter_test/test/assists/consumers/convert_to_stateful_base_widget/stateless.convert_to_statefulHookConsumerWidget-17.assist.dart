// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning, todo
// Offsets for "convert_to_statefulHookConsumerWidget":
// 17: «class Stateless extends StatelessWidget {»
// 18:   const Stateless({super.key});
// ```
// import '../../../test_annotation.dart';
//
// - class Stateless extends StatelessWidget {
// -   const Stateless({super.key});
// -
// -   @override
// + class Stateless extends StatefulHookConsumerWidget {
// +   const Stateless({super.key});
// +
// +   @override
// +   ConsumerState<Stateless> createState() => _StatelessState();
// + }
// +
// + class _StatelessState extends ConsumerState<Stateless> {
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
// Imported up front so that the goldens do not show the assists adding it.
// ignore: unused_import
import 'package:flutter_hooks/flutter_hooks.dart';

import '../../../test_annotation.dart';

class Stateless extends StatefulHookConsumerWidget {
  const Stateless({super.key});

  @override
  ConsumerState<Stateless> createState() => _StatelessState();
}

class _StatelessState extends ConsumerState<Stateless> {
  @override
  Widget build(BuildContext context) {
    return const Placeholder();
  }
}
