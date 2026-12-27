@TestFor.provider_dependencies
library;

import 'package:flutter/widgets.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:riverpod_annotation/experimental/scope.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../test_annotation.dart';

part 'state_not_found.g.dart';

@riverpod
int root(Ref ref) => 0;

@Riverpod(dependencies: [])
int dep(Ref ref) => 0;

@Riverpod(dependencies: [])
int dep2(Ref ref) => 0;

// ignore: riverpod_lint/provider_dependencies
@Dependencies([dep])
class StateNotFound extends ConsumerStatefulWidget {
  @override
  // Can't track down state due to not typing it as StateNotFoundState
  ConsumerState<ConsumerStatefulWidget> createState() {
    // Throwing to avoid "dep" counting as used indirectly.
    throw UnimplementedError();
  }
}

// Hijack generic too to prevent finding the state from the State<T>.
class StateNotFoundState extends ConsumerState<ConsumerStatefulWidget> {
  @override
  Widget build(BuildContext context) {
    ref.watch(depProvider);
    return const Placeholder();
  }
}
