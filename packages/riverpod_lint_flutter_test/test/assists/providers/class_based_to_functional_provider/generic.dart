@TestFor.class_based_to_functional_provider
library;

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../test_annotation.dart';

part 'generic.g.dart';

@riverpod
class Generic<FirstT, /* comment */ SecondT>
    extends _$Generic<FirstT, SecondT> {
  @override
  int build() => 0;
}
