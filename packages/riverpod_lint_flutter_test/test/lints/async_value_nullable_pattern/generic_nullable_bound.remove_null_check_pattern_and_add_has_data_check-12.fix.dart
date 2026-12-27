// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning, todo
// Offsets for "remove_null_check_pattern_and_add_has_data_check":
// 11:     // ignore: riverpod_lint/async_value_nullable_pattern
// 12:     case AsyncValue<TestT>(:«final value?»):
// 13:       print(value);
// ```
//   switch (obj) {
//     // ignore: riverpod_lint/async_value_nullable_pattern
// -     case AsyncValue<TestT>(:final value?):
// +     case AsyncValue<TestT>(:final value, hasValue: true):
//       print(value);
//   }
// ```
@TestFor.async_value_nullable_pattern
@TestFor.remove_null_check_pattern_and_add_has_data_check
library;

import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../test_annotation.dart';

void fn3<TestT extends Object?>(TestT obj) {
  switch (obj) {
    // ignore: riverpod_lint/async_value_nullable_pattern
    case AsyncValue<TestT>(:final value, hasValue: true):
      print(value);
  }
}
