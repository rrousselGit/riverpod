// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning, todo
// Offsets for "provider_dependencies":
// 28: // ignore: riverpod_lint/provider_dependencies
// 29: @Riverpod(keepAlive: false, dependencies: «[dep]»)
// 30: int noDepWithoutComma(Ref ref) {
// ```
//
// // ignore: riverpod_lint/provider_dependencies
// - @Riverpod(keepAlive: false, dependencies: [dep])
// + @Riverpod(keepAlive: false)
// int noDepWithoutComma(Ref ref) {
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

part 'no_dep_without_comma.provider_dependencies-29.fix.g.dart';

@riverpod
int root(Ref ref) => 0;

@Riverpod(dependencies: [])
int dep(Ref ref) => 0;

@Riverpod(dependencies: [])
int dep2(Ref ref) => 0;

// ignore: riverpod_lint/provider_dependencies
@Riverpod(keepAlive: false)
int noDepWithoutComma(Ref ref) {
  return 0;
}
