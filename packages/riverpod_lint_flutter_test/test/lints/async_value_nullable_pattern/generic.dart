@TestFor.async_value_nullable_pattern
@TestFor.remove_null_check_pattern_and_add_has_data_check
library;

import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../test_annotation.dart';

void fn<TestT>(TestT obj) {
  switch (obj) {
    // ignore: riverpod_lint/async_value_nullable_pattern
    case AsyncValue<TestT>(:final value?):
      print(value);
  }
}
