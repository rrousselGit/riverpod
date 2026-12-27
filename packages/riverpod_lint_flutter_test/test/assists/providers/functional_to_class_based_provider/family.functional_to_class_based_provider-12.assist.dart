// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning, todo
// Offsets for "functional_to_class_based_provider":
// 11: @riverpod
// 12: int «exampleFamily»(Ref ref, {required int a, String b = '42'}) {
// 13:   // Hello world
// ```
// /// Some comment
// @riverpod
// - int exampleFamily(Ref ref, {required int a, String b = '42'}) {
// -   // Hello world
// -   return 0;
// + class ExampleFamily extends _$ExampleFamily {
// +   @override
// +   int build({required int a, String b = '42'}) {
// +   // Hello world
// +   return 0;
// + }
// }
// ```
@TestFor.functional_to_class_based_provider
library;

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../test_annotation.dart';

part 'family.functional_to_class_based_provider-12.assist.g.dart';

/// Some comment
@riverpod
class ExampleFamily extends _$ExampleFamily {
  @override
  int build({required int a, String b = '42'}) {
    // Hello world
    return 0;
  }
}
