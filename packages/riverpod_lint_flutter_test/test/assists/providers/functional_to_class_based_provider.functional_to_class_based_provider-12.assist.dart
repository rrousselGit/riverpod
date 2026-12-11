// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning, todo
// Offsets for "functional_to_class_based_provider":
// 11: @riverpod
// 12: int <>example<>(Ref ref) => 0;
// ```
// /// Some comment
// @riverpod
// - int example(Ref ref) => 0;
// + class Example extends _$Example {
// +   @override
// +   int build() => 0;
// + }
//
// /// Some comment
// ```
@TestFor.functional_to_class_based_provider
library;

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../test_annotation.dart';

part 'functional_to_class_based_provider.functional_to_class_based_provider-12.assist.g.dart';

/// Some comment
@riverpod
class Example extends _$Example {
  @override
  int build() => 0;
}

/// Some comment
@riverpod
int exampleFamily(Ref ref, {required int a, String b = '42'}) {
  // Hello world
  return 0;
}

@riverpod
int generic<FirstT, /* comment */ SecondT>(Ref ref) => 0;

@riverpod
int positionalFamily(Ref ref, int a, [String b = '42']) => 0;
