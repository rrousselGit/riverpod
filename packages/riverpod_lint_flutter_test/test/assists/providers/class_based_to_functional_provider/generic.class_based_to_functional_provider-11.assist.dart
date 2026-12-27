// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning, todo
// Offsets for "class_based_to_functional_provider":
// 10: @riverpod
// 11: «class Generic<FirstT, /* comment */ SecondT>
// 12:     extends _$Generic<FirstT, SecondT> {»
// 13:   @override
// ```
//
// @riverpod
// - class Generic<FirstT, /* comment */ SecondT>
// -     extends _$Generic<FirstT, SecondT> {
// -   @override
// -   int build() => 0;
// - }
// + int generic<FirstT, /* comment */ SecondT>(Ref ref) => 0;
// ```
@TestFor.class_based_to_functional_provider
library;

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../test_annotation.dart';

part 'generic.class_based_to_functional_provider-11.assist.g.dart';

@riverpod
int generic<FirstT, /* comment */ SecondT>(Ref ref) => 0;
