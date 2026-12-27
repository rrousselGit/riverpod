// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning, todo
// Offsets for "provider_dependencies":
// 16: // ignore: riverpod_lint/provider_dependencies
// 17: «class SupportsMultipleScopes2 extends ConsumerWidget {
// 18:   @override
// 19:   Widget build(BuildContext context, WidgetRef ref) {
// 20:     ProviderScope(
// 21:       overrides: [depProvider.overrideWith((ref) => 0)],
// 22:       child: DepFamily(),
// 23:     );
//
// 25:     return ProviderScope(
// 26:       overrides: [depFamilyProvider.overrideWith((ref, arg) => 0)],
// 27:       child: DepWidget(),
// 28:     );
// 29:   }
// 30: }»
// ```
//
// // ignore: riverpod_lint/provider_dependencies
// - class SupportsMultipleScopes2 extends ConsumerWidget {
// + @Dependencies([depFamily, dep])
// + class SupportsMultipleScopes2 extends ConsumerWidget {
//   @override
//   Widget build(BuildContext context, WidgetRef ref) {
// ```
@TestFor.provider_dependencies
library;

import 'package:flutter/widgets.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
// Imported up front so that the goldens do not show the fixes adding it.
// ignore: unused_import
import 'package:riverpod_annotation/experimental/scope.dart';
// Imported up front so that the goldens do not show the fixes adding it.
// ignore: unused_import
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../test_annotation.dart';
import 'widgets.dart';

// ignore: riverpod_lint/provider_dependencies
@Dependencies([depFamily, dep])
class SupportsMultipleScopes2 extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ProviderScope(
      overrides: [depProvider.overrideWith((ref) => 0)],
      child: DepFamily(),
    );

    return ProviderScope(
      overrides: [depFamilyProvider.overrideWith((ref, arg) => 0)],
      child: DepWidget(),
    );
  }
}
