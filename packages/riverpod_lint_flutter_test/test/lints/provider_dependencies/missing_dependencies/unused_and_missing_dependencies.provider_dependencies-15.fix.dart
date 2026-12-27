// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning, todo
// Offsets for "provider_dependencies":
// 14: // ignore: riverpod_lint/provider_dependencies
// 15: @Dependencies(«[dep]»)
// 16: class UnusedAndMissingDependencies extends ConsumerWidget {
// ```
//
// // ignore: riverpod_lint/provider_dependencies
// - @Dependencies([dep])
// + @Dependencies([dep2])
// class UnusedAndMissingDependencies extends ConsumerWidget {
//   const UnusedAndMissingDependencies({super.key});
// ```
@TestFor.provider_dependencies
library;

import 'package:flutter/widgets.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:riverpod_annotation/experimental/scope.dart';
// Imported up front so that the goldens do not show the fixes adding it.
// ignore: unused_import
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../test_annotation.dart';
import 'widgets.dart';

// ignore: riverpod_lint/provider_dependencies
@Dependencies([dep2])
class UnusedAndMissingDependencies extends ConsumerWidget {
  const UnusedAndMissingDependencies({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(dep2Provider);
    return const Placeholder();
  }
}
