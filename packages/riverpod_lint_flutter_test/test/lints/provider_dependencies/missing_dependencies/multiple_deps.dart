@TestFor.provider_dependencies
library;

// Imported up front so that the goldens do not show the fixes adding it.
// ignore: unused_import
import 'package:flutter/widgets.dart';
// Imported up front so that the goldens do not show the fixes adding it.
// ignore: unnecessary_import
import 'package:hooks_riverpod/hooks_riverpod.dart';
// Imported up front so that the goldens do not show the fixes adding it.
// ignore: unused_import
import 'package:riverpod_annotation/experimental/scope.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../test_annotation.dart';
import 'widgets.dart';

part 'multiple_deps.g.dart';

@Riverpod(
  keepAlive: false,
  // ignore: riverpod_lint/provider_dependencies
  dependencies: [],
)
int multipleDeps(Ref ref) {
  ref.watch(depProvider);
  ref.watch(dep2Provider);
  return 0;
}
