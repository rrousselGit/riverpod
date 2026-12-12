// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning, todo
// Offsets for "provider_dependencies":
// 38: // ignore: riverpod_lint/provider_dependencies
// 39: @Riverpod(dependencies: «[dep]»)
// 40: int watchGeneratedScopedButMissingDependencies(
// ```
//
// // ignore: riverpod_lint/provider_dependencies
// - @Riverpod(dependencies: [dep])
// + @Riverpod(dependencies: [dep, generatedScoped])
// int watchGeneratedScopedButMissingDependencies(
//   Ref ref,
// ```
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

part 'watch_generated_scoped_but_missing_dependencies.provider_dependencies-39.fix.g.dart';

@Riverpod(dependencies: [])
int dep(Ref ref) => 0;

final scoped = Provider((ref) => 0, dependencies: []);

@Riverpod(dependencies: [])
int generatedScoped(Ref ref) => 0;

final root = Provider((ref) => 0);

@riverpod
int generatedRoot(Ref ref) => 0;

// ignore: riverpod_lint/provider_dependencies
@Riverpod(dependencies: [dep, generatedScoped])
int watchGeneratedScopedButMissingDependencies(Ref ref) {
  ref.watch(depProvider);
  return ref.watch(generatedScopedProvider);
}
