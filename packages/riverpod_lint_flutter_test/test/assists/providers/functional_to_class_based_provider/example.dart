@TestFor.functional_to_class_based_provider
library;

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../test_annotation.dart';

part 'example.g.dart';

/// Some comment
@riverpod
int example(Ref ref) => 0;
