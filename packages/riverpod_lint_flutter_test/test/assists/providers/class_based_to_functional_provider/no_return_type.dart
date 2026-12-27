@TestFor.class_based_to_functional_provider
library;

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../test_annotation.dart';

part 'no_return_type.g.dart';

@riverpod
class NoReturnType extends _$NoReturnType {
  @override
  build() => 0;
}
