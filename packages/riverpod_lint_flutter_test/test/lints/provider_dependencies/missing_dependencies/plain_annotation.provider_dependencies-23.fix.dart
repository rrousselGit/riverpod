// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning, todo
// Offsets for "provider_dependencies":
// 22: // ignore: riverpod_lint/provider_dependencies
// 23: «@riverpod»
// 24: int plainAnnotation(Ref ref) {
// ```
//
// // ignore: riverpod_lint/provider_dependencies
// - @riverpod
// + @Riverpod(dependencies: [dep])
// int plainAnnotation(Ref ref) {
//   ref.watch(depProvider);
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

part 'plain_annotation.provider_dependencies-23.fix.g.dart';

////////////

// ignore: riverpod_lint/provider_dependencies
@Riverpod(dependencies: [dep])
int plainAnnotation(Ref ref) {
  ref.watch(depProvider);
  return 0;
}
