// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning, todo
// Offsets for "provider_dependencies":
// 30:   // ignore: riverpod_lint/provider_dependencies
// 31:   dependencies: «[
// 32:     dep,
// 33:     dep2,
// 34:   ]»,
// 35: )
// ```
//   keepAlive: false,
//   // ignore: riverpod_lint/provider_dependencies
// -   dependencies: [
// -     dep,
// -     dep2,
// -   ],
// +   dependencies: [dep2],
// )
// int extraDep(Ref ref) {
// ```
@TestFor.provider_dependencies
library;

// Imported up front so that the goldens do not show the fixes adding it.
// ignore: unused_import
import 'package:flutter/widgets.dart';
// Imported up front so that the goldens do not show the fixes adding it.
// ignore: unnecessary_import
import 'package:hooks_riverpod/hooks_riverpod.dart';
// Imported up front so that the goldens do not show the fixes adding it.
// ignore: unused_import
import 'package:riverpod_annotation/experimental/scope.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../test_annotation.dart';

part 'extra_dep.provider_dependencies-31.fix.g.dart';

@riverpod
int root(Ref ref) => 0;

@Riverpod(dependencies: [])
int dep(Ref ref) => 0;

@Riverpod(dependencies: [])
int dep2(Ref ref) => 0;

@Riverpod(
  keepAlive: false,
  // ignore: riverpod_lint/provider_dependencies
  dependencies: [dep2],
)
int extraDep(Ref ref) {
  ref.watch(dep2Provider);
  return 0;
}
