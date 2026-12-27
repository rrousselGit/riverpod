// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning, todo
// Offsets for "convert_to_hookConsumerWidget":
// 19: «class ConsumerStatefulWithField extends ConsumerStatefulWidget {»
// 20:   const ConsumerStatefulWithField({
// ```
// }
//
// - class ConsumerStatefulWithField extends ConsumerStatefulWidget {
// -   const ConsumerStatefulWithField({
// -     super.key,
// -     required this.field,
// -     required this.foo,
// -   });
// -
// -   final int field;
// -   final FooClass foo;
// -   static final int staticField = _constantNumber;
// -
// -   @override
// -   ConsumerState<ConsumerStatefulWithField> createState() =>
// -       _ConsumerStatefulWithFieldState();
// - }
// -
// - const _constantNumber = 42;
// -
// - class _ConsumerStatefulWithFieldState
// -     extends ConsumerState<ConsumerStatefulWithField> {
// -   void printFoo() {
// -     print(widget.foo);
// -   }
// -
// -   @override
// -   Widget build(BuildContext context) {
// -     print(widget.field);
// -     printFoo();
// -     return Column(
// -       children: [
// -         Text('${widget.field}'),
// -         Text('${widget.foo.bar}'),
// -         Text('${ConsumerStatefulWithField.staticField}'),
// -       ],
// -     );
// -   }
// - }
// + class ConsumerStatefulWithField extends HookConsumerWidget {
// +   const ConsumerStatefulWithField({
// +     super.key,
// +     required this.field,
// +     required this.foo,
// +   });
// +
// +   final int field;
// +   final FooClass foo;
// +   static final int staticField = _constantNumber;
// +
// +
// +   void printFoo() {
// +     print(foo);
// +   }
// +
// +   @override
// +   Widget build(BuildContext context, WidgetRef ref) {
// +     print(field);
// +     printFoo();
// +     return Column(
// +       children: [
// +         Text('$field'),
// +         Text('${foo.bar}'),
// +         Text('$staticField'),
// +       ],
// +     );
// +   }
// + }
// +
// + const _constantNumber = 42;
//
// ```
@TestFor.convert_to_hookWidget
@TestFor.convert_to_hookConsumerWidget
@TestFor.convert_to_consumerWidget
@TestFor.convert_to_statelessWidget
library;

import 'package:flutter/widgets.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
// Imported up front so that the goldens do not show the assists adding it.
// ignore: unused_import
import 'package:flutter_hooks/flutter_hooks.dart';

import '../../../test_annotation.dart';

class FooClass {
  final bar = 42;
}

class ConsumerStatefulWithField extends HookConsumerWidget {
  const ConsumerStatefulWithField({
    super.key,
    required this.field,
    required this.foo,
  });

  final int field;
  final FooClass foo;
  static final int staticField = _constantNumber;

  void printFoo() {
    print(foo);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    print(field);
    printFoo();
    return Column(
      children: [Text('$field'), Text('${foo.bar}'), Text('$staticField')],
    );
  }
}

const _constantNumber = 42;
