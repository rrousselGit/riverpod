@TestFor.async_value_nullable_pattern
@TestFor.remove_null_check_pattern_and_add_has_data_check
library;

import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../test_annotation.dart';

void fn2<TestT extends Object>(TestT obj) {
  switch (obj) {
    case AsyncValue<TestT>(:final value?):
      print(value);
  }
}
