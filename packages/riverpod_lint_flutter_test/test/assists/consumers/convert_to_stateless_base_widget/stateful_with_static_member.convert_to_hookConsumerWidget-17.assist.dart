// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning, todo
// Offsets for "convert_to_hookConsumerWidget":
// 17: «class StatefulWithStaticMember extends StatefulWidget {»
// 18:   const StatefulWithStaticMember({super.key});
// ```
// import '../../../test_annotation.dart';
//
// - class StatefulWithStaticMember extends StatefulWidget {
// -   const StatefulWithStaticMember({super.key});
// -
// -   @override
// -   State<StatefulWithStaticMember> createState() =>
// -       _StatefulWithStaticMemberState();
// - }
// -
// - class _StatefulWithStaticMemberState extends State<StatefulWithStaticMember> {
// -   // Deleted with the constructor, so its reference to the State stays.
// -   _StatefulWithStaticMemberState()
// -     : initial = _StatefulWithStaticMemberState.value;
// -
// -   final int initial;
// -
// -   static const value = 42;
// -
// -   static int twice() => value * 2;
// -
// -   @override
// -   Widget build(BuildContext context) {
// -     return Text('$value ${_StatefulWithStaticMemberState.twice()}');
// -   }
// - }
// -
// - int readStatic() => _StatefulWithStaticMemberState.value;
// + class StatefulWithStaticMember extends HookConsumerWidget {
// +   const StatefulWithStaticMember({super.key});
// +
// +
// +   static const value = 42;
// +
// +   static int twice() => value * 2;
// +
// +   @override
// +   Widget build(BuildContext context, WidgetRef ref) {
// +     return Text('$value ${StatefulWithStaticMember.twice()}');
// +   }
// + }
// +
// + int readStatic() => StatefulWithStaticMember.value;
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

class StatefulWithStaticMember extends HookConsumerWidget {
  const StatefulWithStaticMember({super.key});

  static const value = 42;

  static int twice() => value * 2;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Text('$value ${StatefulWithStaticMember.twice()}');
  }
}

int readStatic() => StatefulWithStaticMember.value;
