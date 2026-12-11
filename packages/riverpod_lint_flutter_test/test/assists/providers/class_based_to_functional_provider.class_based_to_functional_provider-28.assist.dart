// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning, todo
// Offsets for "class_based_to_functional_provider":
// 27: @riverpod
// 28: <>class <>Generic<><<>FirstT<>, /* comment */ <>SecondT<>>
// 29:     <>extends <>_$Generic<><<>FirstT<>, <>SecondT<>> <>{
// 30:   @override
// ```
//
// @riverpod
// - class Generic<FirstT, /* comment */ SecondT>
// -     extends _$Generic<FirstT, SecondT> {
// -   @override
// -   int build() => 0;
// - }
// + int generic<FirstT, /* comment */ SecondT>(Ref ref) => 0;
//
// @riverpod
// ```
@TestFor.class_based_to_functional_provider
library;

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../test_annotation.dart';

part 'class_based_to_functional_provider.class_based_to_functional_provider-28.assist.g.dart';

/// Some comment
@riverpod
class Example extends _$Example {
  @override
  int build() => 0;
}

/// Some comment
@riverpod
class ExampleFamily extends _$ExampleFamily {
  @override
  int build({required int a, String b = '42'}) {
    // Hello world
    return 0;
  }
}

@riverpod
int generic<FirstT, /* comment */ SecondT>(Ref ref) => 0;

@riverpod
class NoReturnType extends _$NoReturnType {
  @override
  build() => 0;
}
