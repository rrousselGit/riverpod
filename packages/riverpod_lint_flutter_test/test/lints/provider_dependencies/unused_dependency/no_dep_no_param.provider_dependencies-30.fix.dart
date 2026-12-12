// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning, todo
// Offsets for "provider_dependencies":
// 29:   // ignore: riverpod_lint/provider_dependencies
// 30:   dependencies: «[
// 31:     dep,
// 32:   ]»,
// 33: )
// ```
// int dep2(Ref ref) => 0;
//
// - @Riverpod(
// -   // ignore: riverpod_lint/provider_dependencies
// -   dependencies: [
// -     dep,
// -   ],
// - )
// + @riverpod
// int noDepNoParam(Ref ref) {
//   return 0;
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

part 'no_dep_no_param.provider_dependencies-30.fix.g.dart';

@riverpod
int root(Ref ref) => 0;

@Riverpod(dependencies: [])
int dep(Ref ref) => 0;

@Riverpod(dependencies: [])
int dep2(Ref ref) => 0;

@riverpod
int noDepNoParam(Ref ref) {
  return 0;
}
