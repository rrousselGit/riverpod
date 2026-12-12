// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning, todo
// Offsets for "functional_to_class_based_provider":
// 10: @riverpod
// 11: int «positionalFamily»(Ref ref, int a, [String b = '42']) => 0;
// ```
//
// @riverpod
// - int positionalFamily(Ref ref, int a, [String b = '42']) => 0;
// + class PositionalFamily extends _$PositionalFamily {
// +   @override
// +   int build(int a, [String b = '42']) => 0;
// + }
// ```
@TestFor.functional_to_class_based_provider
library;

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../test_annotation.dart';

part 'positional_family.functional_to_class_based_provider-11.assist.g.dart';

@riverpod
class PositionalFamily extends _$PositionalFamily {
  @override
  int build(int a, [String b = '42']) => 0;
}
