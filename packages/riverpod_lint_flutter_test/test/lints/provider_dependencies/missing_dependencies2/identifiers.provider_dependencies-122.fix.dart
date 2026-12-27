// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning, todo
// Offsets for "provider_dependencies":
// 121: // ignore: riverpod_lint/provider_dependencies
// 122: «class FindStateFromClassList extends StatefulWidget {
// 123:   const FindStateFromClassList({super.key});
//
// 125:   @override
// 126:   State<FindStateFromClassList> createState() => _Stateful3State();
// 127: }»
// ```
//
// // ignore: riverpod_lint/provider_dependencies
// - class FindStateFromClassList extends StatefulWidget {
// + @Dependencies([dep])
// + class FindStateFromClassList extends StatefulWidget {
//   const FindStateFromClassList({super.key});
//
// ```
// ignore_for_file: unused_field

@TestFor.provider_dependencies
library;

import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:riverpod_annotation/experimental/scope.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../test_annotation.dart';
// Imported up front so that the goldens do not show the fixes adding it.
// ignore: unused_import
import '../another.dart' as import_alias;
// Imported up front so that the goldens do not show the fixes adding it.
// ignore: unused_import
import '../another.dart';

part 'identifiers.provider_dependencies-122.fix.g.dart';

@Riverpod(dependencies: [])
int dep(Ref ref) => 0;

final scoped = Provider((ref) => 0, dependencies: []);

@Riverpod(dependencies: [])
int generatedScoped(Ref ref) => 0;

final root = Provider((ref) => 0);

@riverpod
int generatedRoot(Ref ref) => 0;

// === @Dependencies ===

// Can specify dependencies on top-level declarations
@Dependencies([dep])
class RootDependenciesClass {
  void foo() {
    fn();
  }
}

// Handle identifiers with dependencies
// ignore: riverpod_lint/provider_dependencies
@Dependencies([dep])
void fn() {}

// ignore: riverpod_lint/provider_dependencies
void fn2() {
  fn();
}

@Dependencies([dep])
void fn3() => fn();

// ignore: riverpod_lint/provider_dependencies
@riverpod
int foo(Ref ref) {
  fn();
  return 0;
}

// Handle widget with dependencies
@Dependencies([dep])
class WidgetDependencies extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    fn();
    return const SizedBox();
  }
}

// ignore: riverpod_lint/provider_dependencies
class WidgetDependencies2 extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return WidgetDependencies();
  }
}

@Dependencies([dep])
class WidgetDependencies3 extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return WidgetDependencies();
  }
}

@Dependencies([dep])
class Stateful extends StatefulWidget {
  const Stateful({super.key});

  @override
  _StatefulState createState() => _StatefulState();
}

class _StatefulState extends State<Stateful> {
  @override
  Widget build(BuildContext context) {
    return WidgetDependencies();
  }
}

// ignore: riverpod_lint/provider_dependencies
@Dependencies([])
class Stateful2 extends StatefulWidget {
  const Stateful2({super.key});

  @override
  _Stateful2State createState() => _Stateful2State();
}

class _Stateful2State extends State<Stateful2> {
  @override
  Widget build(BuildContext context) {
    return WidgetDependencies();
  }
}

// ignore: riverpod_lint/provider_dependencies
@Dependencies([dep])
class FindStateFromClassList extends StatefulWidget {
  const FindStateFromClassList({super.key});

  @override
  State<FindStateFromClassList> createState() => _Stateful3State();
}

class _Stateful3State extends State<FindStateFromClassList> {
  @override
  Widget build(BuildContext context) => WidgetDependencies();
}
