// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning, todo
// Offsets for "provider_dependencies":
// 16: // ignore: riverpod_lint/provider_dependencies
// 17: «class ConditionalScope extends ConsumerWidget {
// 18:   ConditionalScope({super.key, required this.condition});
// 19:   final bool condition;
//
// 21:   @override
// 22:   Widget build(BuildContext context, WidgetRef ref) {
// 23:     return ProviderScope(
// 24:       overrides: [
// 25:         if (condition) depProvider.overrideWithValue(42),
// 26:       ],
// 27:       child: DepWidget(),
// 28:     );
// 29:   }
// 30: }»
// ```
//
// // ignore: riverpod_lint/provider_dependencies
// - class ConditionalScope extends ConsumerWidget {
// + @Dependencies([dep])
// + class ConditionalScope extends ConsumerWidget {
//   ConditionalScope({super.key, required this.condition});
//   final bool condition;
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
class ConditionalScope extends ConsumerWidget {
  ConditionalScope({super.key, required this.condition});
  final bool condition;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ProviderScope(
      overrides: [if (condition) depProvider.overrideWithValue(42)],
      child: DepWidget(),
    );
  }
}
