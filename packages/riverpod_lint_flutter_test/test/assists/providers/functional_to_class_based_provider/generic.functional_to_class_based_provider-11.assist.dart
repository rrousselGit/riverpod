// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning, todo
// Offsets for "functional_to_class_based_provider":
// 10: @riverpod
// 11: int «generic»<FirstT, /* comment */ SecondT>(Ref ref) => 0;
// ```
//
// @riverpod
// - int generic<FirstT, /* comment */ SecondT>(Ref ref) => 0;
// + class Generic<FirstT, /* comment */ SecondT> extends _$Generic<FirstT, /* comment */ SecondT> {
// +   @override
// +   int build() => 0;
// + }
// ```
@TestFor.functional_to_class_based_provider
library;

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../test_annotation.dart';

part 'generic.functional_to_class_based_provider-11.assist.g.dart';

@riverpod
class Generic<FirstT, /* comment */ SecondT>
    extends _$Generic<FirstT, /* comment */ SecondT> {
  @override
  int build() => 0;
}
