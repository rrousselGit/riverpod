// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning, todo
// Offsets for "class_based_to_functional_provider":
// 11: @riverpod
// 12: «class ExampleFamily extends _$ExampleFamily {»
// 13:   @override
// ```
// /// Some comment
// @riverpod
// - class ExampleFamily extends _$ExampleFamily {
// -   @override
// -   int build({required int a, String b = '42'}) {
// -     // Hello world
// -     return 0;
// -   }
// + int exampleFamily(Ref ref, {required int a, String b = '42'}) {
// +     // Hello world
// +     return 0;
// +   }
// ```
@TestFor.class_based_to_functional_provider
library;

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../test_annotation.dart';

part 'family.class_based_to_functional_provider-12.assist.g.dart';

/// Some comment
@riverpod
int exampleFamily(Ref ref, {required int a, String b = '42'}) {
  // Hello world
  return 0;
}
