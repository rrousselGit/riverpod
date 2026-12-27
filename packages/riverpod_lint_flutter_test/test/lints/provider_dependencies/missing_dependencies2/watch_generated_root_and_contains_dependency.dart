// ignore_for_file: unused_field

@TestFor.provider_dependencies
library;

import 'package:hooks_riverpod/hooks_riverpod.dart';
// Imported up front so that the goldens do not show the fixes adding it.
// ignore: unused_import
import 'package:material_ui/material_ui.dart';
// Imported up front so that the goldens do not show the fixes adding it.
// ignore: unused_import
import 'package:riverpod_annotation/experimental/scope.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../test_annotation.dart';
// Imported up front so that the goldens do not show the fixes adding it.
// ignore: unused_import
import '../another.dart' as import_alias;
// Imported up front so that the goldens do not show the fixes adding it.
// ignore: unused_import
import '../another.dart';

part 'watch_generated_root_and_contains_dependency.g.dart';

@Riverpod(dependencies: [])
int dep(Ref ref) => 0;

final scoped = Provider((ref) => 0, dependencies: []);

@Riverpod(dependencies: [])
int generatedScoped(Ref ref) => 0;

final root = Provider((ref) => 0);

@riverpod
int generatedRoot(Ref ref) => 0;

@Riverpod(
  dependencies:
      // The dependency is redundant because it is not a scoped provider
      // ignore: riverpod_lint/provider_dependencies
      [
        generatedRoot,
      ],
)
int watchGeneratedRootAndContainsDependency(
  Ref ref,
) {
  return ref.watch(generatedRootProvider);
}
