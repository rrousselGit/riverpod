// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning, todo
// Offsets for "functional_to_class_based_provider":
// 11: @riverpod
// 12: int «example»(Ref ref) => 0;
// ```
// /// Some comment
// @riverpod
// - int example(Ref ref) => 0;
// + class Example extends _$Example {
// +   @override
// +   int build() => 0;
// + }
// ```
@TestFor.functional_to_class_based_provider
library;

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../test_annotation.dart';

part 'example.functional_to_class_based_provider-12.assist.g.dart';

/// Some comment
@riverpod
class Example extends _$Example {
  @override
  int build() => 0;
}
