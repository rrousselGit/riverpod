@TestFor.functional_to_class_based_provider
library;

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../test_annotation.dart';

part 'positional_family.g.dart';

@riverpod
int positionalFamily(Ref ref, int a, [String b = '42']) => 0;
