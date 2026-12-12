// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning, todo
// Offsets for "provider_dependencies":
// 29: // ignore: riverpod_lint/provider_dependencies
// 30: @Dependencies(«[depFamily]»)
// 31: void depFamilyFn() {}
// ```
//
// // ignore: riverpod_lint/provider_dependencies
// - @Dependencies([depFamily])
// +
// void depFamilyFn() {}
//
// ```
@TestFor.provider_dependencies
library;

import 'package:flutter/widgets.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:riverpod_annotation/experimental/scope.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../test_annotation.dart';

part 'widgets.provider_dependencies-30.fix.g.dart';

@Riverpod(dependencies: [])
int dep(Ref ref) => 0;

@Riverpod(dependencies: [dep])
int transitiveDep(Ref ref) => ref.watch(depProvider);

@Riverpod(dependencies: [])
int dep2(Ref ref) => 0;

@Riverpod(dependencies: [])
int depFamily(Ref ref, int id) => 0;

// ignore: riverpod_lint/provider_dependencies
@Dependencies([dep])
void depFn() {}

// ignore: riverpod_lint/provider_dependencies

void depFamilyFn() {}

@Dependencies([dep])
class DepWidget extends StatelessWidget {
  const DepWidget({super.key, this.child});
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    depFn();
    return const Placeholder();
  }
}

@Dependencies([transitiveDep])
class TransitiveDepWidget extends ConsumerWidget {
  const TransitiveDepWidget({super.key, this.child});
  final Widget? child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(transitiveDepProvider);
    return const Placeholder();
  }
}

@Dependencies([depFamily])
class DepFamily extends StatelessWidget {
  const DepFamily({super.key, this.child});
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    depFamilyFn();
    return const Placeholder();
  }
}
