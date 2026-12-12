// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning, todo
// Offsets for "provider_dependencies":
// 16: // ignore: riverpod_lint/provider_dependencies
// 17: «class AboveScope extends ConsumerWidget {
// 18:   @override
// 19:   Widget build(BuildContext context, WidgetRef ref) {
// 20:     return DepWidget(
// 21:       child: ProviderScope(
// 22:         overrides: [depProvider.overrideWithValue(42)],
// 23:         child: Container(),
// 24:       ),
// 25:     );
// 26:   }
// 27: }»
// ```
//
// // ignore: riverpod_lint/provider_dependencies
// - class AboveScope extends ConsumerWidget {
// + @Dependencies([dep])
// + class AboveScope extends ConsumerWidget {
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
@Dependencies([dep])
class AboveScope extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return DepWidget(
      child: ProviderScope(
        overrides: [depProvider.overrideWithValue(42)],
        child: Container(),
      ),
    );
  }
}
