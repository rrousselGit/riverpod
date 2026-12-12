// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning, todo
// Offsets for "provider_dependencies":
// 20: // ignore: riverpod_lint/provider_dependencies
// 21: «@Riverpod(
// 22:   keepAlive: false,
// 23: )»
// 24: int customAnnotationWithTrailingComma(
// ```
// // ignore: riverpod_lint/provider_dependencies
// @Riverpod(
// -   keepAlive: false,
// +   keepAlive: false, dependencies: [dep],
// )
// int customAnnotationWithTrailingComma(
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
import 'widgets.dart';

part 'custom_annotation_with_trailing_comma.provider_dependencies-21.fix.g.dart';

// ignore: riverpod_lint/provider_dependencies
@Riverpod(keepAlive: false, dependencies: [dep])
int customAnnotationWithTrailingComma(Ref ref) {
  ref.watch(depProvider);
  return 0;
}
