import 'dart:async';

import 'package:mockito/mockito.dart';
import 'package:riverpod/src/internals.dart';
import 'package:test/test.dart';

import '../utils.dart';

void main() {
  test('Type checkers', () async {
    final container = ProviderContainer.test();
    final mut = Mutation<void>();

    expect(
      container.read(mut),
      isA<MutationIdle<void>>()
          .having((e) => e.isIdle, 'isIdle', true)
          .having((e) => e.isPending, 'isPending', false)
          .having((e) => e.hasError, 'hasError', false)
          .having((e) => e.isSuccess, 'isSuccess', false),
    );

    final future = mut.run(container, (_) async {});

    expect(
      container.read(mut),
      isA<MutationPending<void>>()
          .having((e) => e.isIdle, 'isIdle', false)
          .having((e) => e.isPending, 'isPending', true)
          .having((e) => e.hasError, 'hasError', false)
          .having((e) => e.isSuccess, 'isSuccess', false),
    );

    await future;

    expect(
      container.read(mut),
      isA<MutationSuccess<void>>()
          .having((e) => e.isIdle, 'isIdle', false)
          .having((e) => e.isPending, 'isPending', false)
          .having((e) => e.hasError, 'hasError', false)
          .having((e) => e.isSuccess, 'isSuccess', true),
    );

    await mut
        .run(container, (_) async {
          throw Exception('error');
        })
        .catchError((_) {});

    expect(
      container.read(mut),
      isA<MutationError<void>>()
          .having((e) => e.isIdle, 'isIdle', false)
          .having((e) => e.isPending, 'isPending', false)
          .having((e) => e.hasError, 'hasError', true)
          .having((e) => e.isSuccess, 'isSuccess', false),
    );
  });

  group('Mutation', () {
    test('Supports generic mutations', () async {
      final mut = Mutation<num>();
      final mutInt = mut<int>(null);
      final mutDouble = mut<double>(null);

      final confusingMut = mut<num>(null);
      // none should be equal
      expect(mut, isNot(mutInt));
      expect(mut, isNot(mutDouble));
      expect(mutInt, isNot(mutDouble));

      // check for type equality parity
      expect(confusingMut, isNot(mutInt));
      expect(mutInt, isNot(confusingMut));

      // shows that using the same generic
      // with the same key will get the correct value
      expect(mutInt, equals(mut<int>(null)));

      final container = ProviderContainer.test();

      final sub = container.listen<MutationState<num>>(mut, (_, _) {});
      final subInt = container.listen<MutationState<int>>(mutInt, (_, _) {});
      final subDouble = container.listen<MutationState<double>>(
        mutDouble,
        (_, _) {},
      );

      await mut.run(container, (_) async => 9);
      await mutInt.run(container, (_) async => 42);
      await mutDouble.run(container, (_) async => 3.14);

      expect(sub.read(), isMutationSuccess<num>(9));
      expect(subInt.read(), isMutationSuccess<int>(42));
      expect(subDouble.read(), isMutationSuccess<double>(3.14));
    });

    group('.reset', () {
      test('simple flow', () async {
        final mut = Mutation<int>();
        final container = ProviderContainer.test();

        unawaited(mut.run(container, (_) async => 42));
        mut.reset(container);

        expect(container.read(mut), isMutationIdle<int>());
      });

      test('supports being called on an inactive mutation', () async {
        final mut = Mutation<int>();
        final container = ProviderContainer.test();

        mut.reset(container);

        expect(container.read(mut), isMutationIdle<int>());
      });

      test('an in-flight run does not override the reset state', () async {
        final mut = Mutation<int>();
        final container = ProviderContainer.test();
        final completer = Completer<int>();
        final listener = Listener<MutationState<int>>();

        container.listen(mut, listener.call);

        final future = mut.run(container, (_) => completer.future);
        verifyOnly(
          listener,
          listener(
            argThat(isMutationIdle<int>()),
            argThat(isMutationPending<int>()),
          ),
        );

        mut.reset(container);
        verifyOnly(
          listener,
          listener(
            argThat(isMutationPending<int>()),
            argThat(isMutationIdle<int>()),
          ),
        );

        // The run completes after the reset. Its result must not be applied,
        // as the mutation has been explicitly reset to idle in the meantime.
        completer.complete(42);
        await future;

        expect(container.read(mut), isMutationIdle<int>());
        verifyNoMoreInteractions(listener);
      });

      test('an in-flight run error does not override the reset state', () async {
        final mut = Mutation<int>();
        final container = ProviderContainer.test();
        final completer = Completer<int>();
        final listener = Listener<MutationState<int>>();

        container.listen(mut, listener.call);

        final future = mut.run(container, (_) => completer.future);
        expect(future, throwsA(42));
        verifyOnly(
          listener,
          listener(
            argThat(isMutationIdle<int>()),
            argThat(isMutationPending<int>()),
          ),
        );

        mut.reset(container);
        verifyOnly(
          listener,
          listener(
            argThat(isMutationPending<int>()),
            argThat(isMutationIdle<int>()),
          ),
        );

        // The run completes with an error after the reset. Its result must not be applied,
        // as the mutation has been explicitly reset to idle in the meantime.
        completer.completeError(42);
        await null;

        expect(container.read(mut), isMutationIdle<int>());
        verifyNoMoreInteractions(listener);
      });

      test(
        'a run started by a synchronous reset listener is not invalidated',
        () async {
          // `reset` rotates the active transaction. Because `setState` notifies
          // listeners synchronously, a listener may start a new `run` during the
          // reset. That new run must remain valid and able to publish its result.
          final mut = Mutation<int>();
          final container = ProviderContainer.test();
          final firstRun = Completer<int>();
          final secondRun = Completer<int>();
          Future<int>? reentrantRun;

          container.listen<MutationState<int>>(mut, (prev, next) {
            if (next is MutationIdle<int> &&
                prev is MutationPending<int> &&
                reentrantRun == null) {
              reentrantRun = mut.run(container, (_) => secondRun.future);
            }
          });

          final first = mut.run(container, (_) => firstRun.future);
          mut.reset(container);

          expect(container.read(mut), isMutationPending<int>());

          secondRun.complete(7);
          await reentrantRun;

          expect(container.read(mut), isMutationSuccess<int>(7));

          firstRun.complete(1);
          await first.catchError((_) => 0);
        },
      );
    });

    test('overrides ==/hashCode', () {
      expect(Mutation<int>(), isNot(Mutation<int>()));
      expect(Mutation<int>().hashCode, isNot(Mutation<int>().hashCode));

      final mut = Mutation<int>();
      final mut2 = Mutation<int>();
      expect(mut, mut);
      expect(mut, isNot(mut2));
      expect(mut.hashCode, mut.hashCode);
      expect(mut.hashCode, isNot(mut2.hashCode));

      expect(mut(1), mut(1));
      expect(mut(1), isNot(mut2(1)));
      expect(mut(1).hashCode, isNot(mut2(1).hashCode));
      expect(mut(1), isNot(mut(2)));
      expect(mut(1).hashCode, isNot(mut(2).hashCode));
      expect(mut(1), isNot(mut));
      expect(mut(1).hashCode, isNot(mut.hashCode));
    });

    test('toString', () {
      expect(
        Mutation<int>().toString(),
        equalsIgnoringHashCodes('Mutation<int>#00000()'),
      );
      expect(
        Mutation<int>()(1).toString(),
        equalsIgnoringHashCodes('Mutation<int>#00000(1)'),
      );

      expect(
        Mutation<int>(label: 'test').toString(),
        equalsIgnoringHashCodes('Mutation<int>#00000(label: test)'),
      );
      expect(
        Mutation<int>(label: 'test')(1).toString(),
        equalsIgnoringHashCodes('Mutation<int>#00000(1, label: test)'),
      );
    });

    test('Resets to idle if all listeners are removed', () async {
      final mut = Mutation<int>();
      final container = ProviderContainer.test();

      await mut.run(container, (_) async => 0);

      await container.pump();

      expect(container.read(mut), isMutationIdle<int>());
    });

    test('Mutations are independent from one another', () async {
      final mut1 = Mutation<int>();
      final mut2 = mut1('foo');
      final mut3 = mut1('bar');
      final mut4 = Mutation<int>();
      final container = ProviderContainer.test();

      final sub1 = container.listen(mut1, (previous, next) {});
      final sub2 = container.listen(mut2, (previous, next) {});
      final sub3 = container.listen(mut3, (previous, next) {});
      final sub4 = container.listen(mut4, (previous, next) {});

      await mut1.run(container, (_) async => 1);
      await mut2.run(container, (_) async => 2);
      await mut3.run(container, (_) async => 3);
      await mut4.run(container, (_) async => 4);

      expect(container.read(mut1), isMutationSuccess<int>(1));
      expect(container.read(mut2), isMutationSuccess<int>(2));
      expect(container.read(mut3), isMutationSuccess<int>(3));
      expect(container.read(mut4), isMutationSuccess<int>(4));
    });

    group('run', () {
      test('Supports void mutations', () async {
        final mut = Mutation<void>();
        final container = ProviderContainer.test();

        final sub = container.listen(
          mut,
          (previous, next) {},
          fireImmediately: true,
        );

        await mut.run(container, (_) async {});

        expect(container.read(mut), isMutationSuccess<void>());
      });

      test('Concurrent run call ignores the previous run call', () async {
        final mut = Mutation<int>();
        final container = ProviderContainer.test();
        final completer1 = Completer<int>();
        final completer2 = Completer<int>();
        final listener = Listener<MutationState<int>>();

        final sub = container.listen(mut, listener.call);

        final a = mut.run(container, (_) => completer1.future);
        verifyOnly(
          listener,
          listener(
            argThat(isMutationIdle<int>()),
            argThat(isMutationPending<int>()),
          ),
        );

        final b = mut.run(container, (_) => completer2.future);
        verifyNoMoreInteractions(listener);

        completer1.complete(1);
        await a;

        verifyNoMoreInteractions(listener);

        completer2.complete(2);
        await b;

        verifyOnly(
          listener,
          listener(
            argThat(isMutationPending<int>()),
            argThat(isMutationSuccess<int>(2)),
          ),
        );
      });

      test('Success flow', () async {
        final mut = Mutation<int>();
        final container = ProviderContainer.test();
        final listener = Listener<MutationState<int>>();
        final completer = Completer<int>();

        final sub = container.listen(mut, listener.call, fireImmediately: true);

        verifyOnly(
          listener,
          listener(argThat(isNull), argThat(isMutationIdle<int>())),
        );

        final result = mut.run(container, (_) => completer.future);

        verifyOnly(
          listener,
          listener(
            argThat(isMutationIdle<int>()),
            argThat(isMutationPending<int>()),
          ),
        );

        completer.complete(42);
        await null;

        verifyOnly(
          listener,
          listener(
            argThat(isMutationPending<int>()),
            argThat(isMutationSuccess<int>(42)),
          ),
        );

        expect(await result, 42);
      });

      test('Failure flow', () async {
        final mut = Mutation<int>();
        final container = ProviderContainer.test();
        final listener = Listener<MutationState<int>>();
        final onError = ErrorListener();
        final completer = Completer<int>();

        final sub = container.listen(mut, listener.call, fireImmediately: true);

        verifyOnly(
          listener,
          listener(argThat(isNull), argThat(isMutationIdle<int>())),
        );

        final result = mut.run(container, (_) => completer.future);

        // caching errors before they are reported to the zone
        expect(result, throwsA(42));

        verifyOnly(
          listener,
          listener(
            argThat(isMutationIdle<int>()),
            argThat(isMutationPending<int>()),
          ),
        );

        completer.completeError(42);
        await null;

        verifyOnly(
          listener,
          listener(
            argThat(isMutationPending<int>()),
            argThat(isMutationError<int>(error: 42)),
          ),
        );
      });

      test('run does not throw if the container is disposed mid-run', () async {
        final mut = Mutation<int>();
        final container = ProviderContainer.test();
        final completer = Completer<int>();

        container.listen(mut, (_, _) {});

        final future = mut.run(container, (_) => completer.future);

        // Dispose while the mutation is still pending. This closes the internal
        // subscription used by `run`.
        container.dispose();
        completer.complete(42);

        // The run should still complete with its value instead of throwing a
        // "subscription was closed" StateError.
        await expectLater(future, completion(42));
      });
    });

    group('observers', () {
      test('Notifies ProviderObserver', () async {
        final mut = Mutation<int>();
        final observer = ObserverMock();
        final container = ProviderContainer.test(observers: [observer]);
        final completer = Completer<int>();

        final sub = container.listen(mut(1), (previous, next) {});
        final sub2 = container.listen(mut(2), (previous, next) {});

        final first = mut(1).run(container, (_) => completer.future);

        verifyOnly(
          observer,
          observer.mutationStart(
            argThat(
              isProviderObserverContext(mutation: mut(1), container: container),
            ),
            mut(1),
          ),
        );

        completer.complete(42);
        await first;

        verifyOnly(
          observer,
          observer.mutationSuccess(
            argThat(
              isProviderObserverContext(mutation: mut(1), container: container),
            ),
            mut(1),
            argThat(equals(42)),
          ),
        );

        final second = mut(
          2,
        ).run(container, (_) async => throw Exception('error'));

        verifyOnly(
          observer,
          observer.mutationStart(
            argThat(
              isProviderObserverContext(mutation: mut(2), container: container),
            ),
            mut(2),
          ),
        );

        await expectLater(second, throwsA(isA<Exception>()));

        verifyOnly(
          observer,
          observer.mutationError(
            argThat(
              isProviderObserverContext(mutation: mut(2), container: container),
            ),
            mut(2),
            argThat(isA<Exception>()),
            any,
          ),
        );

        // No provider event should be emitted
        verifyNoMoreInteractions(observer);
      });
    });
  });

  group('MutationTransaction', () {
    test(
      'While within `run`, ProviderObserver events log the current mutation',
      () async {
        final mut = Mutation<void>();
        final observer = ObserverMock();
        final container = ProviderContainer.test(observers: [observer]);
        final provider = Provider<int>((ref) => 0);

        unawaited(
          mut.run(container, (tsx) async {
            tsx.get(provider);
          }),
        );

        verify(
          observer.didAddProvider(
            argThat(
              isProviderObserverContext(
                mutation: mut,
                provider: provider,
                container: container,
              ),
            ),
            any,
          ),
        );
      },
    );

    test(
      'Keeps used listenables active until the end of the transaction',
      () async {
        final mut = Mutation<int>();
        final onDispose = OnDisposeMock();
        final futureCompleter = Completer<int>();
        final p = FutureProvider.autoDispose<int>((ref) {
          ref.onDispose(onDispose.call);
          return futureCompleter.future;
        });
        final container = ProviderContainer.test();
        final completer = Completer<void>();

        final f = mut.run(container, (tsx) async {
          tsx.get(p);

          await completer.future;

          return 0;
        });

        await container.pump();
        futureCompleter.complete(42);
        await container.pump();

        verifyZeroInteractions(onDispose);

        completer.complete();
        await completer.future;
        await container.pump();

        verifyOnly(onDispose, onDispose.call());
      },
    );

    test('Invalidates providers from within the mutation', () async {
      var buildCount = 0;
      final provider = Provider<int>((ref) => ++buildCount);
      final container = ProviderContainer.test();
      container.listen(provider, (_, _) {});

      expect(container.read(provider), 1);

      final mut = Mutation<void>();
      await mut.run(container, (tsx) async {
        tsx.invalidate(provider);
      });
      await container.pump();

      expect(container.read(provider), 2);
    });
  });
}
