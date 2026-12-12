// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning, todo
// Offsets for "convert_to_hookConsumerWidget":
// 17: «class StatefulWithMembers extends StatefulWidget {»
// 18:   const StatefulWithMembers({super.key, required this.field});
// ```
// import '../../../test_annotation.dart';
//
// - class StatefulWithMembers extends StatefulWidget {
// -   const StatefulWithMembers({super.key, required this.field});
// -
// -   final int field;
// -
// -   void method() {}
// -
// -   @override
// -   State<StatefulWithMembers> createState() => _StatefulWithMembersState();
// - }
// -
// - class _StatefulWithMembersState extends State<StatefulWithMembers> {
// -   void callMethod() {
// -     widget.method();
// -     // ignore: unnecessary_this
// -     print(this.widget.field);
// -   }
// -
// -   @override
// -   Widget build(BuildContext context) {
// + class StatefulWithMembers extends HookConsumerWidget {
// +   const StatefulWithMembers({super.key, required this.field});
// +
// +   final int field;
// +
// +   void method() {}
// +
// +
// +   void callMethod() {
// +     method();
// +     // ignore: unnecessary_this
// +     print(field);
// +   }
// +
// +   @override
// +   Widget build(BuildContext context, WidgetRef ref) {
//     callMethod();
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

class StatefulWithMembers extends HookConsumerWidget {
  const StatefulWithMembers({super.key, required this.field});

  final int field;

  void method() {}

  void callMethod() {
    method();
    // ignore: unnecessary_this
    print(field);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    callMethod();
    return const Placeholder();
  }
}
