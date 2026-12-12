// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning, todo
// Offsets for "provider_dependencies":
// 26: // ignore: riverpod_lint/provider_dependencies
// 27: @Dependencies(«[
// 28:   dep2,
// 29:   dep,
// 30: ]»)
// 31: void secondUnusedWithTrailingComma() {
// ```
//
// // ignore: riverpod_lint/provider_dependencies
// - @Dependencies([
// -   dep2,
// -   dep,
// + @Dependencies([dep2])
// void secondUnusedWithTrailingComma() {
//   dep2Provider;
// ```
@TestFor.provider_dependencies
library;

// Imported up front so that the goldens do not show the fixes adding it.
// ignore: unused_import
import 'package:flutter/widgets.dart';
// Imported up front so that the goldens do not show the fixes adding it.
// ignore: unnecessary_import
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:riverpod_annotation/experimental/scope.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../test_annotation.dart';

part 'second_unused_with_trailing_comma.provider_dependencies-27.fix.g.dart';

@riverpod
int root(Ref ref) => 0;

@Riverpod(dependencies: [])
int dep(Ref ref) => 0;

@Riverpod(dependencies: [])
int dep2(Ref ref) => 0;

// ignore: riverpod_lint/provider_dependencies
@Dependencies([dep2])
void secondUnusedWithTrailingComma() {
  dep2Provider;
}
