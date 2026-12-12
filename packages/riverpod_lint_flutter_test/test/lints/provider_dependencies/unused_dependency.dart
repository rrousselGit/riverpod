@TestFor.provider_dependencies
library;

import 'package:flutter/widgets.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:riverpod_annotation/experimental/scope.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../test_annotation.dart';

part 'unused_dependency.g.dart';

@riverpod
int root(Ref ref) => 0;

@Riverpod(dependencies: [])
int dep(Ref ref) => 0;

@Riverpod(dependencies: [])
int dep2(Ref ref) => 0;

////////////

// ignore: riverpod_lint/provider_dependencies
@Dependencies([dep])
void fn() {}

@Dependencies([dep])
class Identifiers extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    fn();
    return const Placeholder();
  }
}

// ignore: riverpod_lint/provider_dependencies
@Dependencies([dep2, dep])
void secondUnused() {
  dep2Provider;
}

// ignore: riverpod_lint/provider_dependencies
@Dependencies([
  dep2,
  dep,
])
void secondUnusedWithTrailingComma() {
  dep2Provider;
}
