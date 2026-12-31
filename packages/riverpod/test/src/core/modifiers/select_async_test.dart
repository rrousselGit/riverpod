import 'dart:async';

import 'package:mockito/mockito.dart';
import 'package:riverpod/riverpod.dart';
import 'package:riverpod/src/framework.dart'
    show ContainerReadElement, FutureModifierElement;
import 'package:test/test.dart';

import '../../matrix.dart';
import '../../utils.dart';

void main() {
  group('handles listen(weak: true)', () {
    test('does not initialize the provider until it is used', () async {
      final container = ProviderContainer.test();
      var buildCount = 0;
      var selectCount = 0;
      final provider = FutureProvider<int>((ref) {
        buildCount++;
        return 42;
      });

      final sub = container.listen(
        provider.selectAsync((value) {
          selectCount++;
          return value * 2;
        }),
        (previous, next) {},
        weak: true,
      );

      await container.pump();
      expect(buildCount, 0);
      expect(selectCount, 0);

      container.listen(provider, (previous, next) {});

      expect(await sub.read(), 84);
      expect(buildCount, 1);
      expect(selectCount, 1);
    });

    test('read initializes the provider and waits for its result', () async {
      final container = ProviderContainer.test();
      final completer = Completer<int>();
      var buildCount = 0;
      final provider = FutureProvider<int>((ref) {
        buildCount++;
        return completer.future;
      });

      final sub = container.listen(
        provider.selectAsync((value) => value * 2),
        (previous, next) {},
        weak: true,
      );

      final future = sub.read();
      expect(buildCount, 1);

      completer.complete(21);
      expect(await future, 42);
      expect(sub.read(), same(future));
    });

    test('read selects an already initialized provider', () async {
      final container = ProviderContainer.test();
      var selectCount = 0;
      final provider = FutureProvider<int>((ref) => 21);
      container.listen(provider, (previous, next) {});
      await container.read(provider.future);

      final sub = container.listen(
        provider.selectAsync((value) {
          selectCount++;
          return value * 2;
        }),
        (previous, next) {},
        weak: true,
      );

      await container.pump();
      expect(selectCount, 0);

      expect(await sub.read(), 42);
      expect(selectCount, 1);
    });

    test('read resolves provider errors', () async {
      final container = ProviderContainer.test();
      final completer = Completer<int>();
      final provider = FutureProvider<int>(
        (ref) => completer.future,
        retry: (_, _) => null,
      );

      final sub = container.listen(
        provider.selectAsync((value) => value * 2),
        (previous, next) {},
        weak: true,
      );

      final future = sub.read();
      final expectation = expectLater(
        future,
        throwsProviderException(isStateError),
      );
      completer.completeError(StateError('failed'));

      await expectation;
    });

    test('read resolves errors thrown while creating the provider', () async {
      final container = ProviderContainer.test();
      var createCount = 0;
      final provider = AsyncNotifierProvider<AsyncNotifier<int>, int>(() {
        createCount++;
        throw StateError('failed');
      }, retry: (_, _) => null);

      final sub = container.listen(
        provider.selectAsync((value) => value),
        (previous, next) {},
        weak: true,
      );

      await container.pump();
      expect(createCount, 0);

      await expectLater(sub.read(), throwsProviderException(isStateError));
      expect(createCount, 1);
    });

    test('read resolves selector errors for initialized providers', () async {
      final container = ProviderContainer.test();
      final provider = FutureProvider<int>((ref) => 21);
      container.listen(provider, (previous, next) {});
      await container.read(provider.future);

      final sub = container.listen(
        provider.selectAsync((value) => throw StateError('failed')),
        (previous, next) {},
        weak: true,
      );

      await expectLater(sub.read(), throwsProviderException(isStateError));
    });

    test('read does not keep an auto-dispose provider alive', () async {
      final container = ProviderContainer.test();
      var disposeCount = 0;
      final provider = FutureProvider.autoDispose<int>((ref) {
        ref.onDispose(() => disposeCount++);
        return 21;
      });

      final sub = container.listen(
        provider.selectAsync((value) => value * 2),
        (previous, next) {},
        weak: true,
      );

      expect(await sub.read(), 42);
      expect(disposeCount, 0);

      await container.pump();
      expect(disposeCount, 1);
    });
    test('notifies on the first source change without a read', () async {
      final container = ProviderContainer.test();
      final dep = NotifierProvider(() => SettableNotifier((ref) => 1));
      final provider = FutureProvider((ref) async => ref.watch(dep));
      container.listen(provider, (previous, next) {});
      await container.read(provider.future);

      var selectCount = 0;
      final calls = <Future<int>>[];
      container.listen(
        provider.selectAsync((value) {
          selectCount++;
          return value * 2;
        }),
        (previous, next) => calls.add(next),
        weak: true,
      );
      await container.pump();
      expect(selectCount, 0);
      expect(calls, isEmpty);

      container.read(dep.notifier).state = 2;
      await container.read(provider.future);

      expect(calls, hasLength(1));
      expect(await calls.single, 4);
    });

    test('notifies on the first source error without a read', () async {
      final container = ProviderContainer.test();
      final dep = NotifierProvider(() => SettableNotifier((ref) => 1));
      final provider = FutureProvider<int>((ref) async {
        final value = ref.watch(dep);
        if (value == 2) throw StateError('failed');
        return value;
      }, retry: (_, _) => null);
      container.listen(provider, (previous, next) {});
      await container.read(provider.future);

      var selectCount = 0;
      final calls = <Future<int>>[];
      container.listen(
        provider.selectAsync((value) {
          selectCount++;
          return value * 2;
        }),
        (previous, next) => calls.add(next..ignore()),
        weak: true,
      );
      await container.pump();
      expect(selectCount, 0);
      expect(calls, isEmpty);

      container.read(dep.notifier).state = 2;
      await container.read(provider.future).catchError((Object _) => 0);

      expect(calls, hasLength(1));
      await expectLater(calls.single, throwsProviderException(isStateError));
    });
  });

  group('handles listen(weak: false)', () {
    test('recovers when the initial future is unavailable', () async {
      final container = ProviderContainer.test();
      final provider = FutureProvider<int>((ref) => 2);
      await container.read(provider.future);
      // A failing provider still exposes a Future. Clear the proxy itself
      // to exercise a synchronous read error rather than a failed Future.
      final element =
          container.readProviderElement(provider) as FutureModifierElement<int>;
      element.futureNotifier.result = null;
      final calls = <Future<int>>[];
      final sub = container.listen(
        provider.selectAsync((value) => value * 2),
        (previous, next) => calls.add(next),
      );

      expect(sub.read, throwsProviderException(isStateError));
      await container.pump();
      expect(calls, isEmpty);

      await container.refresh(provider.future);
      await container.pump();
      expect(await calls.single, 4);
      expect(await sub.read(), 4);
    });

    test('notifies listeners when the selected value changes', () async {
      final container = ProviderContainer.test();
      final dep = NotifierProvider(() => SettableNotifier((ref) => 0));
      final provider = FutureProvider((ref) async => ref.watch(dep));
      final calls = <Future<int>>[];

      container.listen(
        provider.selectAsync((value) => value * 2),
        (previous, next) => calls.add(next),
      );
      await container.read(provider.future);
      expect(calls, isEmpty);

      container.read(dep.notifier).state = 1;
      await container.read(provider.future);

      expect(calls, hasLength(1));
      expect(await calls.single, 2);
    });

    test('reads errors thrown while creating the provider', () async {
      final container = ProviderContainer.test();
      final provider = AsyncNotifierProvider<AsyncNotifier<int>, int>(
        () => throw StateError('failed'),
        retry: (_, _) => null,
      );
      final calls = <Future<int>>[];

      final sub = container.listen(
        provider.selectAsync((value) => value),
        (previous, next) => calls.add(next..ignore()),
      );

      await expectLater(sub.read(), throwsProviderException(isStateError));
      expect(calls, isEmpty);
    });

    test('notifies listeners when the provider starts failing', () async {
      final container = ProviderContainer.test();
      final dep = NotifierProvider(() => SettableNotifier((ref) => 0));
      final provider = FutureProvider<int>((ref) async {
        final value = ref.watch(dep);
        if (value == 1) throw StateError('failed');
        return value;
      }, retry: (_, _) => null);
      final calls = <Future<int>>[];

      container.listen(provider.selectAsync((value) => value * 2), (
        previous,
        next,
      ) {
        // Errors are asserted below; avoid reporting them to the zone.
        calls.add(next..ignore());
      });
      await container.read(provider.future);
      expect(calls, isEmpty);

      container.read(dep.notifier).state = 1;
      await container.read(provider.future).catchError((Object _) => 0);

      expect(calls, hasLength(1));
      await expectLater(calls.single, throwsProviderException(isStateError));
    });
  });

  group('If disposed before a value could be emitted', () {
    test('.selectAsync disposes smoothly on a simple .read', () async {
      // regression test for #4316
      final container = ProviderContainer.test(
        retry: (retryCount, error) => null,
      );

      final someProvider = FutureProvider.autoDispose<String>((ref) {
        return Future.value('test');
      });
      final selectAsyncProvider = FutureProvider.autoDispose((ref) {
        return ref.watch(
          someProvider.selectAsync((e) {
            return e;
          }),
        );
      });

      final indexNotifierProvider =
          NotifierProvider.autoDispose<DeferredNotifier<int>, int>(
            () => DeferredNotifier((ref, self) => 0),
          );

      final isZeroProvider = Provider.autoDispose(
        (ref) => ref.watch(indexNotifierProvider.select((value) => value == 0)),
      );

      final future = container.listen(someProvider.future, (_, _) {}).read();
      await future;

      final future2 = container
          .listen(selectAsyncProvider.future, (_, _) {})
          .read();

      final sub = container.listen(isZeroProvider, (previous, next) {});

      // all of following pass
      expect(sub.read(), isTrue);
      expect(container.read(indexNotifierProvider), equals(0));

      container.read(indexNotifierProvider.notifier).state = 1;
      expect(container.read(indexNotifierProvider), equals(1));
      expect(sub.read(), isFalse);

      container.read(indexNotifierProvider.notifier).state = 0;
      expect(container.read(indexNotifierProvider), equals(0));
      expect(sub.read(), isTrue);

      // timeout exception
      await expectLater(future2, completion('test')); // passes
    });

    test('resolves values with `sub.read()`', () async {
      final container = ProviderContainer.test();
      final controller = StreamController<int>();
      final provider = Provider((ref) => ref);
      addTearDown(controller.close);
      final dep = StreamProvider<int>((ref) => controller.stream);

      container.listen(dep, (p, n) {});
      final sub = container.listen(provider, (a, b) {});
      final future = sub.read().watch(dep.selectAsync((data) => data * 2));

      container.invalidate(provider);
      controller.add(21);

      expect(await future, 42);
    });

    test('resolves errors with `sub.read()`', () async {
      final container = ProviderContainer.test();
      final controller = StreamController<int>();
      final provider = Provider((ref) => ref);
      addTearDown(controller.close);
      final dep = StreamProvider<int>(
        (ref) => controller.stream,
        retry: (_, _) => null,
      );

      container.listen(dep, (p, n) {});
      final ref = container.listen(provider, (a, b) {});
      final future = ref.read().watch(dep.selectAsync((data) => data * 2));

      container.invalidate(provider);
      controller.addError('err');

      await expectLater(future, throwsProviderException('err'));
    });

    test(
      'does not notify after the selectAsync subscription is closed',
      () async {
        final container = ProviderContainer.test();

        final refresh = Completer<int>();
        var isRefreshing = false;
        final source = FutureProvider.autoDispose<int>((ref) {
          return isRefreshing ? refresh.future : 1;
        });

        var listenerCalls = 0;
        var selectCount = 0;
        final sourceSub = container.listen(source, (previous, next) {});
        final selectedSub = container.listen(
          source.selectAsync((value) {
            selectCount++;
            return value;
          }),
          (previous, next) => listenerCalls++,
        );

        await container.read(source.future);
        await container.pump();
        expect(selectCount, 1);
        expect(await selectedSub.read(), 1);

        isRefreshing = true;
        container.invalidate(source);
        await container.pump();

        selectedSub.close();
        refresh.complete(2);
        await container.read(source.future);

        expect(sourceSub.read(), const AsyncData(2));
        expect(listenerCalls, 0);
      },
    );

    test('does not report selector errors after the selectAsync subscription '
        'is closed', () async {
      final container = ProviderContainer.test();

      final refresh = Completer<int>();
      var isRefreshing = false;
      var selectCount = 0;
      final source = FutureProvider.autoDispose<int>((ref) {
        return isRefreshing ? refresh.future : 1;
      });

      final sourceSub = container.listen(source, (previous, next) {});
      final selectedSub = container.listen(
        source.selectAsync((value) {
          selectCount++;
          if (value == 2) throw StateError('selector failed');
          return value;
        }),
        (previous, next) {},
        weak: true,
      );

      expect(selectCount, 0);

      isRefreshing = true;
      container.invalidate(source);
      await container.pump();

      selectedSub.close();
      refresh.complete(2);
      await container.read(source.future);

      expect(sourceSub.read(), const AsyncData(2));
    });
  });

  test('implements ProviderSubscription.read on AsyncData', () async {
    final container = ProviderContainer.test();
    final dep = NotifierProvider(() => SettableNotifier((ref) => 0));
    final provider = FutureProvider((ref) async => ref.watch(dep));

    final sub = container.listen(
      provider.selectAsync((data) => data.isEven),
      (prev, next) {},
    );

    expect(await sub.read(), true);

    container.read(dep.notifier).state += 2;
    await container.read(provider.future);

    expect(await sub.read(), true);

    container.read(dep.notifier).state++;
    await container.read(provider.future);

    expect(await sub.read(), false);
  });

  test('implements ProviderSubscription.read on AsyncError', () async {
    final container = ProviderContainer.test();
    final dep = NotifierProvider(() => SettableNotifier((ref) => 0));
    final provider = FutureProvider<int>(
      (ref) => Future.error(ref.watch(dep)),
      retry: (_, _) => null,
    );

    final sub = container.listen<Future<bool>>(
      provider.selectAsync((data) => data.isEven),
      (prev, next) {
        // workaround to the fact that throwA(2) later in the test
        // will be called _after_ the failing future is reported to the zone,
        // marking the test as failing when the future is in fact caught
        next.ignore();
      },
    );

    await expectLater(sub.read(), throwsProviderException(0));

    container.read(dep.notifier).state += 2;
    await container.read(provider.future).catchError((Object? _) => 0);

    await expectLater(sub.read(), throwsProviderException(2));
  });

  test('when selector throws, returns a failing future', () async {
    final container = ProviderContainer.test();
    final dep = NotifierProvider(() => SettableNotifier((ref) => 0));
    final provider = FutureProvider((ref) async => ref.watch(dep));

    final sub = container.listen<Future<Object?>>(
      provider.selectAsync((data) => throw data),
      (prev, next) {
        // workaround to the fact that throwA(2) later in the test
        // will be called _after_ the failing future is reported to the zone,
        // marking the test as failing when the future is in fact caught
        next.ignore();
      },
    );
    await expectLater(sub.read(), throwsProviderException(0));

    container.read(dep.notifier).state += 2;
    await container.read(provider.future);

    await expectLater(sub.read(), throwsProviderException(2));
  });

  test('handles fireImmediately: true on AsyncLoading', () async {
    final container = ProviderContainer.test();
    final provider = FutureProvider((ref) async => 0);
    final listener = Listener<Future<bool>>();

    container.listen(
      provider.selectAsync((data) => data.isEven),
      listener.call,
      fireImmediately: true,
    );

    final result =
        verify(listener(argThat(isNull), captureAny)).captured.single
            as Future<bool>;
    verifyNoMoreInteractions(listener);
    expect(await result, true);
  });

  test('handles fireImmediately: true on AsyncData', () async {
    final container = ProviderContainer.test();
    final provider = FutureProvider((ref) => 0);
    final listener = Listener<Future<bool>>();

    container.listen(
      provider.selectAsync((data) => data.isEven),
      listener.call,
      fireImmediately: true,
    );

    final result =
        verify(listener(argThat(isNull), captureAny)).captured.single
            as Future<bool>;
    verifyNoMoreInteractions(listener);
    expect(await result, true);
  });

  test('handles fireImmediately: true on AsyncError', () async {
    final container = ProviderContainer.test();
    final provider = FutureProvider<int>((ref) => throw StateError('0'));
    final listener = Listener<Future<bool>>();

    container.listen(
      provider.selectAsync((data) => data.isEven),
      listener.call,
      fireImmediately: true,
    );

    final result =
        verify(listener(argThat(isNull), captureAny)).captured.single
            as Future<bool>;
    verifyNoMoreInteractions(listener);
    await expectLater(result, throwsProviderException(isStateError));
  });

  test('handles fireImmediately: false', () async {
    final container = ProviderContainer.test();
    final provider = FutureProvider((ref) async => 0);
    final listener = Listener<Future<bool>>();

    container.listen(
      provider.selectAsync((data) => data.isEven),
      listener.call,
    );

    verifyZeroInteractions(listener);
  });

  test(
    'catching errors in the future is not necessary if the error is coming from AsyncError',
    () async {
      final container = ProviderContainer.test();
      final provider = FutureProvider<int>((ref) => throw StateError('err'));

      container.listen(
        provider.selectAsync((data) => data.isEven),
        (prev, next) {},
        fireImmediately: true,
      );

      // If somehow the future failed, it would be sent to the zone,
      // making the test fail
    },
  );

  test('handles multiple AsyncLoading at once then data', () async {
    final container = ProviderContainer.test();
    final provider = AsyncNotifierProvider<AsyncNotifier<int>, int>(
      () => DeferredAsyncNotifier((ref, self) {
        final completer = Completer<int>();
        ref.onDispose(() => completer.complete(84));

        return completer.future;
      }),
    );

    final sub = container.listen(
      provider.selectAsync((data) => data + 40),
      (prev, next) {},
    );

    expect(sub.read(), completion(42));

    final notifier = container.read(provider.notifier);
    notifier.state = const AsyncLoading<int>().copyWithPrevious(
      const AsyncValue<int>.data(0),
    );
    notifier.state = const AsyncLoading<int>().copyWithPrevious(
      const AsyncError<int>('err', StackTrace.empty),
    );
    notifier.state = const AsyncLoading<int>();
    notifier.state = const AsyncData(2);

    // the previous unawaited `completion` should resolve with 2+40
  });

  test('can watch async selectors', () async {
    final container = ProviderContainer.test();
    var buildCount = 0;
    final dep = NotifierProvider(() => SettableNotifier((ref) => 0));
    final a = FutureProvider((ref) async => ref.watch(dep));
    final b = FutureProvider((ref) {
      buildCount++;
      return ref.watch(a.selectAsync((value) => value % 10));
    });

    container.listen(a, (p, n) {});
    container.listen(b, (p, n) {});

    expect(container.read(a), const AsyncLoading<int>());
    expect(container.read(b), const AsyncLoading<int>());
    expect(await container.read(b.future), 0);
    expect(buildCount, 1);

    container.read(dep.notifier).state = 1;
    expect(
      container.read(a),
      const AsyncLoading<int>().copyWithPrevious(
        const AsyncData(0),
        isRefresh: false,
      ),
    );
    expect(container.read(b), const AsyncData(0));
    expect(buildCount, 1);

    await container.read(a.future);
    expect(await container.read(b.future), 1);
    expect(buildCount, 2);

    container.read(dep.notifier).state = 11;
    expect(
      container.read(a),
      const AsyncLoading<int>().copyWithPrevious(
        const AsyncData(1),
        isRefresh: false,
      ),
    );
    expect(container.read(b), const AsyncData(1));
    expect(buildCount, 2);

    await container.read(a.future);
    expect(await container.read(b.future), 1);
    expect(buildCount, 2);

    container.read(dep.notifier).state = 12;
    expect(
      container.read(a),
      const AsyncLoading<int>().copyWithPrevious(
        const AsyncData(11),
        isRefresh: false,
      ),
    );
    expect(container.read(b), const AsyncData(1));
    expect(buildCount, 2);

    await container.read(a.future);
    expect(await container.read(b.future), 2);
    expect(buildCount, 3);
  });

  test('can watch async selectors (autoDispose)', () async {
    final container = ProviderContainer.test();
    var buildCount = 0;
    final dep = NotifierProvider(() => SettableNotifier((ref) => 0));
    final a = FutureProvider.autoDispose((ref) async => ref.watch(dep));
    final b = FutureProvider.autoDispose((ref) {
      buildCount++;
      return ref.watch(a.selectAsync((value) => value % 10));
    });

    container.listen(a, (p, n) {});
    container.listen(b, (p, n) {});

    expect(container.read(b), const AsyncLoading<int>());
    expect(container.read(b), const AsyncLoading<int>());
    expect(await container.read(b.future), 0);
    expect(buildCount, 1);

    container.read(dep.notifier).state = 1;
    expect(
      container.read(a),
      const AsyncLoading<int>().copyWithPrevious(
        const AsyncData(0),
        isRefresh: false,
      ),
    );
    expect(container.read(b), const AsyncData(0));
    expect(buildCount, 1);

    await container.read(a.future);
    expect(await container.read(b.future), 1);
    expect(buildCount, 2);

    container.read(dep.notifier).state = 11;
    expect(
      container.read(a),
      const AsyncLoading<int>().copyWithPrevious(
        const AsyncData(1),
        isRefresh: false,
      ),
    );
    expect(container.read(b), const AsyncData(1));
    expect(buildCount, 2);

    await container.read(a.future);
    expect(await container.read(b.future), 1);
    expect(buildCount, 2);

    container.read(dep.notifier).state = 12;
    expect(
      container.read(a),
      const AsyncLoading<int>().copyWithPrevious(
        const AsyncData(11),
        isRefresh: false,
      ),
    );
    expect(container.read(b), const AsyncData(1));
    expect(buildCount, 2);

    await container.read(a.future);
    expect(await container.read(b.future), 2);
    expect(buildCount, 3);
  });

  group('Supports ProviderContainer.read', () {
    test('and resolves with data', () async {
      final container = ProviderContainer.test();
      final provider = FutureProvider((ref) async => 0);

      container.listen(provider, (p, n) {});

      expect(
        container.read(provider.selectAsync((data) => data.toString())),
        completion('0'),
      );
    });

    test('resolves with error', () async {
      final container = ProviderContainer.test();
      final provider = FutureProvider<int>(
        (ref) async => throw StateError('err'),
      );

      container.listen(provider, (p, n) {});

      expect(
        container.read(provider.selectAsync((data) => data)),
        throwsProviderException(isStateError),
      );
    });

    test('emits exceptions inside selectors as Future.error', () async {
      final container = ProviderContainer.test();
      final provider = FutureProvider<int>((ref) async => 42);

      container.listen(provider, (p, n) {});

      await expectLater(
        container.read(provider.selectAsync((data) => throw StateError('err'))),
        throwsProviderException(isStateError),
      );
    });
  });
}
