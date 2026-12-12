@TestFor.class_based_to_functional_provider
library;

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../test_annotation.dart';

part 'class_based_to_functional_provider.g.dart';

@riverpod
class Generic<FirstT, /* comment */ SecondT>
    extends _$Generic<FirstT, SecondT> {
  @override
  int build() => 0;
}

@riverpod
class NoReturnType extends _$NoReturnType {
  @override
  build() => 0;
}
