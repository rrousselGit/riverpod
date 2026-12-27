@TestFor.functional_to_class_based_provider
library;

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../test_annotation.dart';

part 'generic.g.dart';

@riverpod
int generic<FirstT, /* comment */ SecondT>(Ref ref) => 0;
