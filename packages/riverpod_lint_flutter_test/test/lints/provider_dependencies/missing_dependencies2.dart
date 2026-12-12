// ignore_for_file: unused_field

@TestFor.provider_dependencies
library;

import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:riverpod_annotation/experimental/scope.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../test_annotation.dart';
import 'another.dart' as import_alias;
import 'another.dart';

part 'missing_dependencies2.g.dart';

@Riverpod(dependencies: [])
int dep(Ref ref) => 0;

final scoped = Provider((ref) => 0, dependencies: []);

@Riverpod(dependencies: [])
int generatedScoped(Ref ref) => 0;

final root = Provider((ref) => 0);

@riverpod
int generatedRoot(Ref ref) => 0;

// Specifying @Dependencies on class members requires specifying them on
// the class too:
class MemberDependencies {
  // ignore: riverpod_lint/provider_dependencies
  @Dependencies([dep])
  int build() => 0;
}

// ignore: riverpod_lint/provider_dependencies
@Dependencies([])
class CanUpdateMultipleDependenciesAtOnce {
  // ignore: riverpod_lint/provider_dependencies
  @Dependencies([])
  int build(WidgetRef ref) {
    ref.watch(depProvider);
    return 0;
  }
}

// Counts @Riverpod dependencies too
@Riverpod(dependencies: [dep])
class RiverpodDependencies extends _$RiverpodDependencies {
  @Dependencies([dep])
  @override
  int build() {
    ref.watch(depProvider);
    return 0;
  }
}

// ignore: riverpod_lint/provider_dependencies
@riverpod
int crossFileDependency(Ref ref) {
  ref.watch(anotherNonEmptyScopedProvider);
  return 0;
}
