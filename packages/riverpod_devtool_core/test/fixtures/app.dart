// The application that the tests inspect through its VM service.
import 'dart:io';

import 'dart:async';

import 'package:riverpod/misc.dart';
import 'package:riverpod/riverpod.dart';
// To hold rebuilds, as Flutter does.
import 'package:riverpod/src/framework.dart'
    show InternalProviderContainer, Task, Vsync;

class Counter extends Notifier<int> {
  @override
  int build() => 0;

  void increment() => state++;

  /// Increments, with the providers that depend on this one rebuilt only
  /// after [_heldRebuild], as Flutter rebuilds them at its next frame. The
  /// frame of the change is published once they rebuilt: until then, the
  /// devtool has to wait for it.
  void incrementWithHeldRebuild() {
    final vsyncs = ref.container.scheduler.flutterVsyncs;
    vsyncs.add(_heldRebuild);
    try {
      state++;
    } finally {
      vsyncs.remove(_heldRebuild);
    }
  }
}

/// Runs the rebuilds of providers some time later, unlike a microtask or a
/// timer of no duration, which run before the devtool can ask for frames.
final class _HeldRebuild implements Vsync {
  const _HeldRebuild();

  void Function() _later(Task task) =>
      Timer(const Duration(milliseconds: 300), task.call).cancel;

  @override
  void Function()? scheduleRefresh(Task task) => _later(task);

  @override
  void Function()? scheduleDispose(Task task) => _later(task);
}

const _heldRebuild = _HeldRebuild();

final counterProvider = NotifierProvider<Counter, int>(
  Counter.new,
  name: 'counterProvider',
);

final doubleProvider = Provider<int>(
  name: 'doubleProvider',
  (ref) => ref.watch(counterProvider) * 2,
);

class User {
  User(this.name, {required this.tags});

  final String name;
  final List<String> tags;
  final _secret = 42;

  String get greeting => 'Hello $name ($_secret)';
}

final userProvider = FutureProvider.family<User, String>(
  name: 'userProvider',
  (ref, name) async => User(name, tags: ['a', 'b']),
);

final valuesProvider = Provider<Map<String, Object?>>(
  name: 'valuesProvider',
  (ref) => {
    'record': (1, name: 'named'),
    'set': {1.5},
    'type': int,
    'null': null,
    'bool': true,
    'closure': () {},
    'user': User('jane', tags: []),
    'loading': const AsyncLoading<int>(progress: .5),
    'error': AsyncError<int>('oops', StackTrace.empty),
    'exception': Exception('boom'),
    'stackTrace': StackTrace.current,
  },
);

void main() {
  // Keep the application running until the test kills it, or until the
  // test dies without killing it, which closes the stdin of the application.
  stdin.listen(null, onDone: () => exit(0));

  debugTrackProviderCreation = true;
  final container = ProviderContainer();
  container.listen(doubleProvider, (_, _) {});
  container.listen(userProvider('john'), (_, _) {});
  container.listen(valuesProvider, (_, _) {});

  // Tells the test that providers can be inspected.
  print('ready');
}
