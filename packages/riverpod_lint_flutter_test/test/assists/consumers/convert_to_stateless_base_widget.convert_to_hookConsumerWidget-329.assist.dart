// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning, todo
// Offsets for "convert_to_hookConsumerWidget":
// 329: «class StatefulWithStaticEdgeCases extends StatefulWidget {»
// 330:   const StatefulWithStaticEdgeCases({super.key});
// ```
// int readStatic() => _StatefulWithStaticMemberState.value;
//
// - class StatefulWithStaticEdgeCases extends StatefulWidget {
// -   const StatefulWithStaticEdgeCases({super.key});
// -
// -   static int first() => 1;
// -
// -   int get size => 1;
// -
// -   @override
// -   State<StatefulWithStaticEdgeCases> createState() {
// -     // Deleted with createState, so its reference to the State stays.
// -     _StatefulWithStaticEdgeCasesState.counter++;
// -     return _StatefulWithStaticEdgeCasesState();
// -   }
// - }
// -
// - // Between the widget and its State, so it moves after the widget.
// - int readCounter() =>
// -     _StatefulWithStaticEdgeCasesState.counter +
// -     _StatefulWithStaticEdgeCasesState.sizeOf(
// -       const StatefulWithStaticEdgeCases(),
// -     );
// -
// - @Deprecated(_StatefulWithStaticEdgeCasesState.reason) // Deleted with the State.
// - class _StatefulWithStaticEdgeCasesState
// -     extends State<StatefulWithStaticEdgeCases> {
// -   _StatefulWithStaticEdgeCasesState() {
// -     _StatefulWithStaticEdgeCasesState.counter = 1;
// -   }
// -
// -   // Assigned by the constructor, but static, so it moves.
// -   static int counter = 0;
// -
// -   static const reason = 'unused';
// -
// -   // One declaration with two variables, moved once.
// -   static final a = StatefulWithStaticEdgeCases.first(),
// -       b = StatefulWithStaticEdgeCases.first();
// -
// -   // Reads another widget, so its receiver is kept.
// -   static int sizeOf(StatefulWithStaticEdgeCases other) => other.size;
// -
// -   @override
// -   Widget build(
// -     BuildContext context, [
// -     // Replaced with the parameters, so its reference to the State stays.
// -     String label = _StatefulWithStaticEdgeCasesState.reason,
// -   ]) => Text('$counter $a $b');
// - }
// + class StatefulWithStaticEdgeCases extends HookConsumerWidget {
// +   const StatefulWithStaticEdgeCases({super.key});
// +
// +   static int first() => 1;
// +
// +   int get size => 1;
// +
// +
// +   // Assigned by the constructor, but static, so it moves.
// +   static int counter = 0;
// +
// +   static const reason = 'unused';
// +
// +   // One declaration with two variables, moved once.
// +   static final a = first(),
// +       b = first();
// +
// +   // Reads another widget, so its receiver is kept.
// +   static int sizeOf(StatefulWithStaticEdgeCases other) => other.size;
// +
// +   @override
// +   Widget build(BuildContext context, WidgetRef ref) => Text('$counter $a $b');
// + }
// +
// + // Between the widget and its State, so it moves after the widget.
// + int readCounter() =>
// +     StatefulWithStaticEdgeCases.counter +
// +     StatefulWithStaticEdgeCases.sizeOf(
// +       const StatefulWithStaticEdgeCases(),
// +     );
//
// ```
@TestFor.convert_to_hookWidget
@TestFor.convert_to_hookConsumerWidget
@TestFor.convert_to_consumerWidget
@TestFor.convert_to_statelessWidget
library;

import 'package:flutter/widgets.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

import '../../test_annotation.dart';

class Stateless extends StatelessWidget {
  const Stateless({super.key});

  @override
  Widget build(BuildContext context) {
    return const Placeholder();
  }
}

class StatelessWithComma extends StatelessWidget {
  const StatelessWithComma({super.key});

  @override
  Widget build(BuildContext context) {
    return const Placeholder();
  }
}

class Hook extends HookWidget {
  const Hook({super.key});

  @override
  Widget build(BuildContext context) {
    return const Placeholder();
  }
}

class HookConsumer extends HookConsumerWidget {
  const HookConsumer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return const Placeholder();
  }
}

class Stateful extends StatefulWidget {
  const Stateful({super.key});

  @override
  State<Stateful> createState() => _StatefulState();
}

class _StatefulState extends State<Stateful> {
  /// Hello world
  @override
  Widget build(BuildContext context) {
    // Some comments
    return const Placeholder();
  }
}

class ExplicitCreateState extends StatefulWidget {
  const ExplicitCreateState({super.key});

  @override
  ExplicitCreateStateState createState() => ExplicitCreateStateState();
}

class ExplicitCreateStateState extends State<ExplicitCreateState> {
  @override
  Widget build(BuildContext context) {
    return const Placeholder();
  }
}

class HookStateful extends StatefulHookWidget {
  const HookStateful({super.key});

  @override
  State<HookStateful> createState() => HookStatefulState();
}

class HookStatefulState extends State<HookStateful> {
  @override
  Widget build(BuildContext context) {
    return const Placeholder();
  }
}

class ConsumerStateful extends ConsumerStatefulWidget {
  const ConsumerStateful({super.key});

  @override
  ConsumerState<ConsumerStateful> createState() => _ConsumerStatefulState();
}

class _ConsumerStatefulState extends ConsumerState<ConsumerStateful> {
  @override
  Widget build(BuildContext context) {
    return const Placeholder();
  }
}

class HookConsumerStateful extends StatefulHookConsumerWidget {
  const HookConsumerStateful({super.key});

  @override
  ConsumerState<HookConsumerStateful> createState() =>
      _HookConsumerStatefulState();
}

class _HookConsumerStatefulState extends ConsumerState<HookConsumerStateful> {
  @override
  Widget build(BuildContext context) {
    return const Placeholder();
  }
}

class MyConsumer extends ConsumerWidget {
  const MyConsumer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return const Placeholder();
  }
}

class StatelessWithField extends StatelessWidget {
  const StatelessWithField({super.key, required this.field});

  final int field;
  static final int staticField = 42;

  @override
  Widget build(BuildContext context) {
    return Column(children: [Text('$field'), Text('$staticField')]);
  }
}

class HookConsumerWithField extends HookConsumerWidget {
  const HookConsumerWithField({super.key, required this.field});

  final int field;
  static final int staticField = 42;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(children: [Text('$field'), Text('$staticField')]);
  }
}

class FooClass {
  final bar = 42;
}

class ConsumerStatefulWithField extends ConsumerStatefulWidget {
  const ConsumerStatefulWithField({
    super.key,
    required this.field,
    required this.foo,
  });

  final int field;
  final FooClass foo;
  static final int staticField = _constantNumber;

  @override
  ConsumerState<ConsumerStatefulWithField> createState() =>
      _ConsumerStatefulWithFieldState();
}

const _constantNumber = 42;

class _ConsumerStatefulWithFieldState
    extends ConsumerState<ConsumerStatefulWithField> {
  void printFoo() {
    print(widget.foo);
  }

  @override
  Widget build(BuildContext context) {
    print(widget.field);
    printFoo();
    return Column(
      children: [
        Text('${widget.field}'),
        Text('${widget.foo.bar}'),
        Text('${ConsumerStatefulWithField.staticField}'),
      ],
    );
  }
}

class StatefulWithMembers extends StatefulWidget {
  const StatefulWithMembers({super.key, required this.field});

  final int field;

  void method() {}

  @override
  State<StatefulWithMembers> createState() => _StatefulWithMembersState();
}

class _StatefulWithMembersState extends State<StatefulWithMembers> {
  void callMethod() {
    widget.method();
    // ignore: unnecessary_this
    print(this.widget.field);
  }

  @override
  Widget build(BuildContext context) {
    callMethod();
    return const Placeholder();
  }
}

class StatefulWithStateMembers extends StatefulWidget {
  // Not const, as the State has a mutable field, which moves to the widget.
  // ignore: prefer_const_constructors_in_immutables
  StatefulWithStateMembers({super.key, required this.field});

  final int field;

  @override
  State<StatefulWithStateMembers> createState() =>
      _StatefulWithStateMembersState(0);
}

class _StatefulWithStateMembersState extends State<StatefulWithStateMembers> {
  _StatefulWithStateMembersState(this.formal) : initialized = 1 {
    assigned = 2;
  }

  final int formal;
  final int initialized;
  late final int assigned;
  final int moved = 3;
  int mutable = 4;

  @override
  void initState() {
    super.initState();
  }

  @override
  void didChangeDependencies() => super.didChangeDependencies();

  @override
  void didUpdateWidget(StatefulWithStateMembers oldWidget) =>
      super.didUpdateWidget(oldWidget);

  // Changes what super receives, so it moves.
  @override
  void debugFillProperties(properties) =>
      super.debugFillProperties(properties..emptyBodyDescription = 'empty');

  int sum() => moved + mutable + widget.field;

  // Empty, but not an override, so it moves.
  void onTap() {}

  @override
  Widget build(BuildContext context) {
    return GestureDetector(onTap: onTap, child: Text('${sum()}'));
  }
}

class StatefulWithStaticMember extends StatefulWidget {
  const StatefulWithStaticMember({super.key});

  @override
  State<StatefulWithStaticMember> createState() =>
      _StatefulWithStaticMemberState();
}

class _StatefulWithStaticMemberState extends State<StatefulWithStaticMember> {
  // Deleted with the constructor, so its reference to the State stays.
  _StatefulWithStaticMemberState()
    : initial = _StatefulWithStaticMemberState.value;

  final int initial;

  static const value = 42;

  static int twice() => value * 2;

  @override
  Widget build(BuildContext context) {
    return Text('$value ${_StatefulWithStaticMemberState.twice()}');
  }
}

int readStatic() => _StatefulWithStaticMemberState.value;

class StatefulWithStaticEdgeCases extends HookConsumerWidget {
  const StatefulWithStaticEdgeCases({super.key});

  static int first() => 1;

  int get size => 1;

  // Assigned by the constructor, but static, so it moves.
  static int counter = 0;

  static const reason = 'unused';

  // One declaration with two variables, moved once.
  static final a = first(), b = first();

  // Reads another widget, so its receiver is kept.
  static int sizeOf(StatefulWithStaticEdgeCases other) => other.size;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Text('$counter $a $b');
}

// Between the widget and its State, so it moves after the widget.
int readCounter() =>
    StatefulWithStaticEdgeCases.counter +
    StatefulWithStaticEdgeCases.sizeOf(const StatefulWithStaticEdgeCases());
