// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning, todo
// Offsets for "provider_dependencies":
// 39:   // ignore: riverpod_lint/provider_dependencies
// 40:   @Dependencies(«[dep]»)
// 41:   int build() => 0;
// ```
// class MemberDependencies {
//   // ignore: riverpod_lint/provider_dependencies
// -   @Dependencies([dep])
// +
//   int build() => 0;
// }
// ```
// ignore_for_file: unused_field

@TestFor.provider_dependencies
library;

import 'package:hooks_riverpod/hooks_riverpod.dart';
// Imported up front so that the goldens do not show the fixes adding it.
// ignore: unused_import
import 'package:material_ui/material_ui.dart';
import 'package:riverpod_annotation/experimental/scope.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../test_annotation.dart';
// Imported up front so that the goldens do not show the fixes adding it.
// ignore: unused_import
import '../another.dart' as import_alias;
// Imported up front so that the goldens do not show the fixes adding it.
// ignore: unused_import
import '../another.dart';

part 'member_dependencies.provider_dependencies-40.fix.g.dart';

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

  int build() => 0;
}
