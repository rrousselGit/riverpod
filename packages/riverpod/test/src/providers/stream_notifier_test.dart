import 'dart:async';

import 'package:async/async.dart' hide DelegatingStream;
import 'package:meta/meta.dart';
import 'package:mockito/mockito.dart';
import 'package:riverpod/misc.dart' show ProviderDisposedException;
import 'package:riverpod/riverpod.dart';
import 'package:riverpod/src/framework.dart' show UnmountedRefException;
import 'package:test/test.dart';

import '../../third_party/fake_async.dart';
import '../matrix.dart';
import '../utils.dart';

void main() {
  streamNotifierProviderFactory.createGroup((factory) {
    test('filters state update by == by default', () async {
      final provider = factory.simpleTestProvider<Equal<int>>(
        (ref, _) => Stream.value(Equal(42)),
      );
      final container = ProviderContainer.test();
      final listener = Listener<AsyncValue<Equal<int>>>();

      container.listen(provider, listener.call);
      // ignore: riverpod_lint/avoid_ref_read_future, https://github.com/rrousselGit/riverpod/issues/5022
      await container.read(provider.future);
      clearInteractions(listener);

      final notifier = container.read(provider.notifier);
      final firstState = notifier.state;

      // voluntarily assigning the same value
      final self = notifier.state;
      notifier.state = self;

      verifyZeroInteractions(listener);

      notifier.state = AsyncData(Equal(42));

      verifyZeroInteractions(listener);

      notifier.state = AsyncData(Equal(21));

      verifyOnly(listener, listener(firstState, AsyncData(Equal(21))));
    });

    test('closes the StreamSubscription upon disposing the provider', () async {
      final onCancel = OnCancel();
      final container = ProviderContainer.test();
      final provider = factory.simpleTestProvider<int>((ref, _) {
        final controller = StreamController<int>();
        ref.onDispose(() {
          controller.addError(42);
          controller.close();
        });

        return DelegatingStream(
          controller.stream,
          onSubscriptionCancel: onCancel.call,
        );
      });

      container.listen(provider, (previous, next) {});
      // ignore: riverpod_lint/avoid_ref_read_future, https://github.com/rrousselGit/riverpod/issues/5022
      final future = container.read(provider.future);

      container.dispose();

      verifyOnly(onCancel, onCancel());

      await expectLater(future, throwsA(isA<ProviderDisposedException>()));
    });

    test('Pauses the Stream when the provider is paused', () {
      final streamController = StreamController<int>();
      addTearDown(streamController.close);

      final onSubPause = OnPause();
      final onSubResume = OnResume();

      final container = ProviderContainer.test();

      final provider = factory.simpleTestProvider((ref, _) {
        return DelegatingStream(
          streamController.stream,
          onSubscriptionPause: onSubPause.call,
          onSubscriptionResume: onSubResume.call,
        );
      });

      final sub = container.listen(provider, (previous, next) {});

      verifyZeroInteractions(onSubPause);
      verifyZeroInteractions(onSubResume);

      sub.pause();

      verifyOnly(onSubPause, onSubPause());
      verifyZeroInteractions(onSubResume);

      sub.resume();

      verifyOnly(onSubResume, onSubResume());
      verifyNoMoreInteractions(onSubPause);
    });

    test('keeps post-await dependencies alive during rebuild', () async {
      final container = ProviderContainer.test();
      var dependencyDisposeCount = 0;
      var gate = Completer<void>();
      addTearDown(() {
        if (!gate.isCompleted) gate.complete();
      });

      final dependency = NotifierProvider.autoDispose(
        () => DeferredNotifier<int>((ref, _) {
          ref.onDispose(() => dependencyDisposeCount++);
          return 0;
        }),
      );
      final provider = factory.simpleTestProvider<int>((ref, _) async* {
        await gate.future;

        yield ref.watch(dependency);
      });

      container.listen(provider, (previous, next) {});

      gate.complete();
      // ignore: riverpod_lint/avoid_ref_read_future, https://github.com/rrousselGit/riverpod/issues/5022
      await expectLater(container.read(provider.future), completion(0));

      gate = Completer<void>();
      container.read(dependency.notifier).state++;
      await container.pump();

      expect(dependencyDisposeCount, 0);

      gate.complete();
      // ignore: riverpod_lint/avoid_ref_read_future, https://github.com/rrousselGit/riverpod/issues/5022
      await expectLater(container.read(provider.future), completion(1));
      expect(dependencyDisposeCount, 0);
    });

    group('retry', () {
      test(
        'handles retry',
        () => fakeAsync((fake) async {
          final container = ProviderContainer.test();
          var err = Exception('foo');
          final stack = StackTrace.current;
          final controller = StreamController<AsyncValue<int>>();
          addTearDown(controller.close);
          final queue = StreamQueue(controller.stream);
          addTearDown(queue.cancel);
          final provider = factory.deferredProvider<int>(
            (ref, _) => Error.throwWithStackTrace(err, stack),
            retry: (_, _) => const Duration(seconds: 1),
          );

          final sub = container.listen(provider, fireImmediately: true, (a, b) {
            controller.add(b);
          });
          await queue.next;

          expect(
            sub.read(),
            isAsyncLoading<int>(error: err, stackTrace: stack, retrying: true),
          );

          err = Exception('bar');

          fake.elapse(const Duration(seconds: 1));
          fake.flushMicrotasks();

          await queue.next;

          expect(
            sub.read(),
            isAsyncLoading<int>(error: err, stackTrace: stack, retrying: true),
          );
        }),
      );

      test(
        'manually setting the state to an error does not cause a retry',
        () => fakeAsync((fake) async {
          final container = ProviderContainer.test();
          var retryCount = 0;
          late Ref r;
          final provider = factory.simpleTestProvider<int>(
            retry: (_, _) {
              retryCount++;
              return const Duration(seconds: 1);
            },
            (ref, self) {
              self.state = const AsyncValue<int>.data(0);
              return const Stream.empty();
            },
          );
          final listener = Listener<AsyncValue<int>>();

          container.listen(provider, fireImmediately: true, listener.call);

          expect(retryCount, 0);

          container.read(provider.notifier).state = AsyncValue<int>.error(
            Error(),
            StackTrace.current,
          );

          expect(retryCount, 0);
        }),
      );
    });

    test('Cannot share a Notifier instance between providers ', () {
      final container = ProviderContainer.test();
      final notifier = factory.deferredNotifier((ref, _) => Stream.value(0));

      final provider = factory.provider<int>(() => notifier);
      final provider2 = factory.provider<int>(() => notifier);

      container.read(provider);

      expect(container.read(provider2), isA<AsyncError<int>>());
    });

    test('Cannot properties inside onDispose', () {
      final container = ProviderContainer.test();
      late TestStreamNotifier<int> notifier;
      late List<Object?> errors;
      final provider = factory.simpleTestProvider((ref, self) {
        ref.onDispose(() {
          errors = captureErrors([
            () => notifier.state,
            () => notifier.state = const AsyncData(42),
            () => notifier.future,
          ]);
        });
        return Stream.value(0);
      });

      container.listen(provider.notifier, (prev, next) {});
      notifier = container.read(provider.notifier);

      container.dispose();

      expect(errors, everyElement(isA<AssertionError>()));
    });

    test('Using the notifier after dispose throws', () async {
      final container = ProviderContainer.test();
      final provider = factory.simpleTestProvider(
        (ref, self) => Stream.value(0),
      );

      container.listen(provider.notifier, (prev, next) {});
      final notifier = container.read(provider.notifier);

      container.dispose();

      expect(() => notifier.state, throwsA(isA<UnmountedRefException>()));
      expect(() => notifier.future, throwsA(isA<UnmountedRefException>()));
      expect(
        () => notifier.state = const AsyncData(42),
        throwsA(isA<UnmountedRefException>()),
      );
      expect(
        () => notifier.update((p1) => 42),
        throwsA(isA<UnmountedRefException>()),
      );
    });

    group('supports AsyncValue transition', () {
      test(
        'performs seamless copyWithPrevious if triggered by ref.invalidate/ref.refresh',
        () async {
          final container = ProviderContainer.test();
          var count = 0;
          final provider = factory.simpleTestProvider(
            (ref, self) => Stream.value(count++),
          );

          container.listen(provider, (previous, next) {});

          // ignore: riverpod_lint/avoid_ref_read_future, https://github.com/rrousselGit/riverpod/issues/5022
          await expectLater(container.read(provider.future), completion(0));
          expect(container.read(provider), const AsyncData(0));

          expect(
            container.refresh(provider),
            const AsyncLoading<int>().copyWithPrevious(const AsyncData(0)),
          );

          // ignore: riverpod_lint/avoid_ref_read_future, https://github.com/rrousselGit/riverpod/issues/5022
          await expectLater(container.read(provider.future), completion(1));
          expect(container.read(provider), const AsyncData(1));

          container.invalidate(provider);

          expect(
            container.read(provider),
            const AsyncLoading<int>().copyWithPrevious(const AsyncData(1)),
          );
          // ignore: riverpod_lint/avoid_ref_read_future, https://github.com/rrousselGit/riverpod/issues/5022
          await expectLater(container.read(provider.future), completion(2));
          expect(container.read(provider), const AsyncData(2));
        },
      );

      test(
        'performs seamless:false copyWithPrevious on `state = AsyncLoading()`',
        () async {
          final container = ProviderContainer.test();
          final provider = factory.simpleTestProvider(
            (ref, self) => Stream.value(0),
          );

          final sub = container.listen(provider.notifier, (previous, next) {});

          // ignore: riverpod_lint/avoid_ref_read_future, https://github.com/rrousselGit/riverpod/issues/5022
          await expectLater(container.read(provider.future), completion(0));
          expect(container.read(provider), const AsyncData(0));

          sub.read().state = const AsyncLoading<int>();

          expect(
            sub.read().state,
            const AsyncLoading<int>().copyWithPrevious(
              const AsyncData(0),
              isRefresh: false,
            ),
          );
        },
      );

      test(
        'performs seamless:false copyWithPrevious if triggered by a dependency change',
        () async {
          final container = ProviderContainer.test();
          final dep = NotifierProvider(() => SettableNotifier((ref) => 0));
          final provider = factory.simpleTestProvider(
            (ref, self) => Stream.value(ref.watch(dep)),
          );

          container.listen(provider, (previous, next) {});

          // ignore: riverpod_lint/avoid_ref_read_future, https://github.com/rrousselGit/riverpod/issues/5022
          await expectLater(container.read(provider.future), completion(0));
          expect(container.read(provider), const AsyncData(0));

          container.read(dep.notifier).state++;
          expect(
            container.read(provider),
            const AsyncLoading<int>().copyWithPrevious(
              const AsyncData(0),
              isRefresh: false,
            ),
          );

          // ignore: riverpod_lint/avoid_ref_read_future, https://github.com/rrousselGit/riverpod/issues/5022
          await expectLater(container.read(provider.future), completion(1));
          expect(container.read(provider), const AsyncData(1));
        },
      );

      test(
        'performs seamless:false copyWithPrevious if both triggered by a dependency change and ref.refresh',
        () async {
          final container = ProviderContainer.test();
          final dep = NotifierProvider(() => SettableNotifier((ref) => 0));
          final provider = factory.simpleTestProvider(
            (ref, self) => Stream.value(ref.watch(dep)),
          );

          container.listen(provider, (previous, next) {});

          // ignore: riverpod_lint/avoid_ref_read_future, https://github.com/rrousselGit/riverpod/issues/5022
          await expectLater(container.read(provider.future), completion(0));
          expect(container.read(provider), const AsyncData(0));

          container.read(dep.notifier).state++;
          expect(
            container.refresh(provider),
            const AsyncLoading<int>().copyWithPrevious(
              const AsyncData(0),
              isRefresh: false,
            ),
          );

          // ignore: riverpod_lint/avoid_ref_read_future, https://github.com/rrousselGit/riverpod/issues/5022
          await expectLater(container.read(provider.future), completion(1));
          expect(container.read(provider), const AsyncData(1));
        },
      );
    });

    test('does not notify listeners when refreshed during loading', () async {
      final provider = factory.simpleTestProvider(
        (ref, self) => Stream.value(0),
      );
      final container = ProviderContainer.test();
      final listener = Listener<AsyncValue<int>>();

      container.listen(provider, listener.call, fireImmediately: true);

      verifyOnly(listener, listener(null, const AsyncLoading()));

      container.refresh(provider);

      // ignore: riverpod_lint/avoid_ref_read_future, https://github.com/rrousselGit/riverpod/issues/5022
      await container.read(provider.future);

      verifyOnly(listener, listener(const AsyncLoading(), const AsyncData(0)));
    });

    group('listenSelf', () {
      test('can remove the listener', () async {
        final container = ProviderContainer.test();
        final listener = Listener<AsyncValue<int>>();
        late final RemoveListener remove;
        final provider = factory.simpleTestProvider<int>((ref, self) {
          remove = self.listenSelf(listener.call);
          return Stream.value(42);
        });

        container.listen(provider.notifier, (previous, next) {});
        clearInteractions(listener);

        remove();

        container.read(provider.notifier).state = const AsyncData(42);

        verifyZeroInteractions(listener);
      });

      test('supports listenSelf', () {
        final listener = Listener<AsyncValue<int>>();
        final onError = ErrorListener();
        final provider = factory.simpleTestProvider<int>((ref, self) {
          self.listenSelf(listener.call, onError: onError.call);
          Error.throwWithStackTrace(42, StackTrace.empty);
        });
        final container = ProviderContainer.test(retry: (_, _) => null);

        container.listen(provider, (previous, next) {});

        verifyOnly(
          listener,
          listener(
            const AsyncLoading<int>(),
            const AsyncError<int>(42, StackTrace.empty),
          ),
        );
        verifyZeroInteractions(onError);

        container.read(provider.notifier).state = const AsyncData(42);

        verifyNoMoreInteractions(onError);
        verifyOnly(
          listener,
          listener(
            const AsyncError<int>(42, StackTrace.empty),
            const AsyncData<int>(42),
          ),
        );
      });
    });

    test(
      'converts StreamNotifier.build into an AsyncData if the future completes',
      () async {
        final provider = factory.simpleTestProvider(
          (ref, self) => Stream.value(0),
        );
        final container = ProviderContainer.test();
        final listener = Listener<AsyncValue<int>>();

        container.listen(provider, listener.call, fireImmediately: true);

        verifyOnly(listener, listener(null, const AsyncLoading()));
        expect(
          container.read(provider.notifier).state,
          const AsyncLoading<int>(),
        );

        // ignore: riverpod_lint/avoid_ref_read_future, https://github.com/rrousselGit/riverpod/issues/5022
        expect(await container.read(provider.future), 0);

        verifyOnly(
          listener,
          listener(const AsyncLoading(), const AsyncData(0)),
        );
        expect(
          container.read(provider.notifier).state,
          const AsyncData<int>(0),
        );
      },
    );

    test(
      'converts StreamNotifier.build into an AsyncError if the future fails',
      () async {
        final provider = factory.simpleTestProvider<int>(
          (ref, _) => Stream.error(0, StackTrace.empty),
        );
        final container = ProviderContainer.test(retry: (_, _) => null);
        final listener = Listener<AsyncValue<int>>();

        container.listen(provider, listener.call, fireImmediately: true);

        verifyOnly(listener, listener(null, const AsyncLoading()));
        expect(
          container.read(provider.notifier).state,
          const AsyncLoading<int>(),
        );

        // ignore: riverpod_lint/avoid_ref_read_future, https://github.com/rrousselGit/riverpod/issues/5022
        await expectLater(container.read(provider.future), throwsA(0));

        verifyOnly(
          listener,
          listener(const AsyncLoading(), const AsyncError(0, StackTrace.empty)),
        );
        expect(
          container.read(provider.notifier).state,
          const AsyncError<int>(0, StackTrace.empty),
        );
      },
    );

    test('supports cases where the StreamNotifier constructor throws', () async {
      final provider = factory.provider<int>(
        () => Error.throwWithStackTrace(0, StackTrace.empty),
      );
      final container = ProviderContainer.test(retry: (_, _) => null);
      final listener = Listener<AsyncValue<int>>();

      container.listen(provider, listener.call, fireImmediately: true);

      verifyOnly(
        listener,
        listener(null, const AsyncError(0, StackTrace.empty)),
      );
      expect(
        () => container.read(provider.notifier),
        throwsProviderException(0),
      );

      // ignore: riverpod_lint/avoid_ref_read_future, https://github.com/rrousselGit/riverpod/issues/5022
      await expectLater(container.read(provider.future), throwsA(0));
    });

    test(
      'synchronously emits AsyncError if StreamNotifier.build throws synchronously',
      () async {
        final provider = factory.simpleTestProvider<int>(
          (ref, _) => Error.throwWithStackTrace(42, StackTrace.empty),
        );
        final container = ProviderContainer.test(retry: (_, _) => null);
        final listener = Listener<AsyncValue<int>>();

        container.listen(provider, listener.call, fireImmediately: true);

        verifyOnly(
          listener,
          listener(null, const AsyncError(42, StackTrace.empty)),
        );
        expect(
          container.read(provider.notifier).state,
          const AsyncError<int>(42, StackTrace.empty),
        );
        // ignore: riverpod_lint/avoid_ref_read_future, https://github.com/rrousselGit/riverpod/issues/5022
        await expectLater(container.read(provider.future), throwsA(42));
      },
    );

    test(
      'stops listening to the previous future data when the provider rebuilds',
      () async {
        final container = ProviderContainer.test();
        final dep = NotifierProvider(() => SettableNotifier((ref) => 0));
        final completers = {0: Completer<int>.sync(), 1: Completer<int>.sync()};
        final provider = factory.simpleTestProvider<int>(
          (ref, _) => Stream.fromFuture(completers[ref.watch(dep)]!.future),
        );
        final listener = Listener<AsyncValue<int>>();

        container.listen(provider, listener.call);

        expect(
          // ignore: riverpod_lint/avoid_ref_read_future, https://github.com/rrousselGit/riverpod/issues/5022
          container.read(provider.future),
          completion(21),
          reason:
              'The provider rebuilt while the future was still pending, '
              'so .future should resolve with the next value',
        );
        verifyZeroInteractions(listener);
        expect(container.read(provider), const AsyncLoading<int>());

        container.read(dep.notifier).state++;
        completers[0]!.complete(42);

        verifyZeroInteractions(listener);

        // ignore: riverpod_lint/avoid_ref_read_future, https://github.com/rrousselGit/riverpod/issues/5022
        expect(container.read(provider.future), completion(21));
        expect(container.read(provider), const AsyncLoading<int>());

        completers[1]!.complete(21);

        // ignore: riverpod_lint/avoid_ref_read_future, https://github.com/rrousselGit/riverpod/issues/5022
        expect(await container.read(provider.future), 21);
        expect(container.read(provider), const AsyncData<int>(21));
      },
    );

    test(
      'stops listening to the previous future error when the provider rebuilds',
      () async {
        final container = ProviderContainer.test(retry: (_, _) => null);
        final dep = NotifierProvider(() => SettableNotifier((ref) => 0));
        final completers = {0: Completer<int>.sync(), 1: Completer<int>.sync()};
        final provider = factory.simpleTestProvider<int>(
          (ref, _) => Stream.fromFuture(completers[ref.watch(dep)]!.future),
        );
        final listener = Listener<AsyncValue<int>>();

        container.listen(provider, listener.call);

        expect(
          // ignore: riverpod_lint/avoid_ref_read_future, https://github.com/rrousselGit/riverpod/issues/5022
          container.read(provider.future),
          throwsA(21),
          reason:
              'The provider rebuilt while the future was still pending, '
              'so .future should resolve with the next value',
        );
        verifyZeroInteractions(listener);
        expect(container.read(provider), const AsyncLoading<int>());

        container.read(dep.notifier).state++;
        completers[0]!.completeError(42, StackTrace.empty);

        verifyZeroInteractions(listener);

        // ignore: riverpod_lint/avoid_ref_read_future, https://github.com/rrousselGit/riverpod/issues/5022
        expect(container.read(provider.future), throwsA(21));
        expect(container.read(provider), const AsyncLoading<int>());

        completers[1]!.completeError(21, StackTrace.empty);

        // ignore: riverpod_lint/avoid_ref_read_future, https://github.com/rrousselGit/riverpod/issues/5022
        await expectLater(container.read(provider.future), throwsA(21));
        expect(
          container.read(provider),
          const AsyncError<int>(21, StackTrace.empty),
        );
      },
    );

    group('StreamNotifier.state', () {
      test(
        'when manually modifying the state, the new exposed value contains the previous state when possible',
        () async {
          final provider = factory.simpleTestProvider<int>(
            (ref, _) => Stream.value(0),
          );
          final container = ProviderContainer.test();

          final sub = container.listen(provider.notifier, (previous, next) {});
          // ignore: riverpod_lint/avoid_ref_read_future, https://github.com/rrousselGit/riverpod/issues/5022
          await container.read(provider.future);

          final newState = AsyncData(84);
          final newLoading = AsyncLoading<int>();
          final newError = AsyncError<int>(84, StackTrace.empty);

          sub.read().state = newState;

          expect(sub.read().state, same(newState));

          sub.read().state = newLoading;

          expect(
            sub.read().state,
            const AsyncLoading<int>().copyWithPrevious(
              newState,
              isRefresh: false,
            ),
          );

          sub.read().state = newError;

          expect(
            sub.read().state,
            newError.copyWithPrevious(
              const AsyncLoading<int>().copyWithPrevious(
                newState,
                isRefresh: false,
              ),
            ),
          );
        },
      );

      test('can be read inside build', () {
        final dep = NotifierProvider(() => SettableNotifier((ref) => 0));
        late AsyncValue<int> state;
        final provider = factory.provider<int>(() {
          late TestStreamNotifier<int> notifier;
          return notifier = factory.deferredNotifier<int>((ref, _) {
            state = notifier.state;
            return Stream.value(ref.watch(dep));
          });
        });
        final container = ProviderContainer.test();

        container.listen(provider, (previous, next) {});

        expect(state, const AsyncLoading<int>());

        container.read(provider.notifier).state = const AsyncData(42);
        container.refresh(provider);

        expect(
          state,
          const AsyncLoading<int>().copyWithPrevious(const AsyncData(42)),
        );
      });

      test('notifies listeners when the setter is called', () async {
        final provider = factory.simpleTestProvider(
          (ref, self) => Stream.value(0),
        );
        final container = ProviderContainer.test();
        final listener = Listener<AsyncValue<int>>();

        // Skip the loading
        await container.listen(provider.future, (previous, next) {}).read();

        container.listen(provider, listener.call);

        verifyZeroInteractions(listener);

        container.read(provider.notifier).state = const AsyncData(42);

        verifyOnly(listener, listener(const AsyncData(0), const AsyncData(42)));
      });
    });

    group('StreamNotifier.future', () {
      test(
        'when disposed during loading, resolves with the content of StreamNotifier.build',
        () async {
          final container = ProviderContainer.test();
          final completer = Completer<int>.sync();
          addTearDown(() => completer.complete(42));
          final provider = factory.simpleTestProvider<int>(
            (ref, _) => Stream.fromFuture(completer.future),
          );

          // ignore: riverpod_lint/avoid_ref_read_future, https://github.com/rrousselGit/riverpod/issues/5022
          final future = container.read(provider.future);
          expect(future, throwsA(isA<ProviderDisposedException>()));

          container.dispose();
        },
      );

      test('going data > loading while the future is still pending. '
          'Resolves with error', () async {
        final container = ProviderContainer.test();
        final completer = Completer<int>.sync();
        addTearDown(() => completer.complete(42));
        final provider = factory.simpleTestProvider<int>(
          (ref, _) => Stream.fromFuture(completer.future),
        );

        container.read(provider);
        container.read(provider.notifier).state = const AsyncData(42);
        container.read(provider.notifier).state = const AsyncLoading<int>();

        // ignore: riverpod_lint/avoid_ref_read_future, https://github.com/rrousselGit/riverpod/issues/5022
        final future = container.read(provider.future);
        expect(future, throwsA(isA<ProviderDisposedException>()));

        container.dispose();
      });

      test(
        'if going back to loading after future resolved, throws ProviderDisposedException',
        () async {
          final container = ProviderContainer.test();
          final completer = Completer<int>.sync();
          final provider = factory.simpleTestProvider<int>(
            (ref, _) => Stream.fromFuture(completer.future),
          );

          container.listen(provider, (previous, next) {});

          completer.complete(42);

          container.read(provider.notifier).state = const AsyncData(42);
          container.read(provider.notifier).state = const AsyncLoading<int>();

          // ignore: riverpod_lint/avoid_ref_read_future, https://github.com/rrousselGit/riverpod/issues/5022
          final future = container.read(provider.future);

          container.dispose();

          await expectLater(future, throwsA(isA<ProviderDisposedException>()));
        },
      );

      test(
        'resolves with the new state if StreamNotifier.state is modified during loading',
        () async {
          final container = ProviderContainer.test();
          final completer = Completer<int>.sync();
          final provider = factory.simpleTestProvider<int>(
            (ref, _) => Stream.fromFuture(completer.future),
          );
          final listener = Listener<Future<int>>();

          final sub = container.listen(provider.notifier, (previous, next) {});
          container.listen(provider.future, listener.call);

          expect(sub.read().future, completion(21));

          sub.read().state = const AsyncData(21);

          completer.complete(42);

          expect(sub.read().future, completion(42));
          final capture = verifyOnly(
            listener,
            listener(captureAny, captureAny),
          ).captured;

          expect(capture.length, 2);
          expect(capture.first, completion(21));
          expect(capture.last, completion(42));
        },
      );

      test(
        'resolves with the new state when notifier.state is changed',
        () async {
          final container = ProviderContainer.test();
          final provider = factory.simpleTestProvider<int>(
            (ref, _) => Stream.value(0),
          );
          final listener = Listener<Future<int>>();

          final sub = container.listen(provider.notifier, (previous, next) {});
          container.listen(
            provider.future,
            listener.call,
            fireImmediately: true,
          );

          await expectLater(sub.read().future, completion(0));
          verifyOnly(
            listener,
            listener(argThat(equals(null)), argThat(completion(0))),
          );

          sub.read().state = const AsyncData(1);

          await expectLater(sub.read().future, completion(1));
        },
      );

      test('returns a Future identical to that of .future', () {
        final listener = OnBuildMock();
        final dep = NotifierProvider(() => SettableNotifier((ref) => 0));
        final provider = factory.simpleTestProvider<int>((ref, _) {
          listener();
          return Stream.value(ref.watch(dep));
        });
        final container = ProviderContainer.test();

        container.listen(provider.notifier, (previous, next) {});
        final notifier = container.read(provider.notifier);

        // ignore: riverpod_lint/avoid_ref_read_future, https://github.com/rrousselGit/riverpod/issues/5022
        expect(notifier.future, same(container.read(provider.future)));
      });
    });

    test(
      'Can override StreamNotifier.updateShouldNotify to change the default filter logic',
      () async {
        final provider = factory.simpleTestProvider<Equal<int>>(
          (ref, _) => Stream.value(Equal(42)),
          updateShouldNotify: (a, b) => a != b,
        );
        final container = ProviderContainer.test();
        final listener = Listener<AsyncValue<Equal<int>>>();

        // Skip the loading
        await container.listen(provider.future, (previous, next) {}).read();

        container.listen(provider, listener.call);
        final notifier = container.read(provider.notifier);

        // voluntarily assigning the same value
        final self = notifier.state;
        notifier.state = self;

        verifyZeroInteractions(listener);

        notifier.state = AsyncData(Equal(42));

        verifyZeroInteractions(listener);

        notifier.state = AsyncData(Equal(21));

        verifyOnly(
          listener,
          listener(AsyncData(Equal(42)), AsyncData(Equal(21))),
        );
      },
    );

    group('AsyncNotifier.update', () {
      test('passes in the latest state', () async {
        final container = ProviderContainer.test();
        final provider = factory.simpleTestProvider<int>(
          (ref, _) => Stream.value(0),
        );

        // Skip the loading
        await container.listen(provider.future, (previous, next) {}).read();

        final sub = container.listen(provider.notifier, (prev, next) {});

        expect(container.read(provider), const AsyncData<int>(0));

        await expectLater(sub.read().update((prev) => prev + 1), completion(1));
        await expectLater(sub.read().future, completion(1));
        await expectLater(sub.read().update((prev) => prev + 1), completion(2));
      });

      test('can specify onError to handle error scenario', () async {
        final container = ProviderContainer.test(retry: (_, _) => null);
        final provider = factory.simpleTestProvider<int>(
          (ref, _) => Error.throwWithStackTrace(42, StackTrace.empty),
        );
        var callCount = 0;
        Object? actualErr;
        Object? actualStack;

        final sub = container.listen(provider.notifier, (prev, next) {});

        expect(
          container.read(provider),
          const AsyncError<int>(42, StackTrace.empty),
        );

        await expectLater(
          sub.read().update(
            (prev) {
              callCount++;
              return prev;
            },
            onError: (err, stack) {
              actualErr = err;
              actualStack = stack;
              return 21;
            },
          ),
          completion(21),
        );
        expect(callCount, 0);
        expect(actualErr, 42);
        expect(actualStack, StackTrace.empty);
        expect(container.read(provider), const AsyncData(21));
      });

      test(
        'executes immediately with current state if a state is available',
        () async {
          final container = ProviderContainer.test();
          final provider = factory.simpleTestProvider<int>(
            (ref, _) => Stream.value(1),
          );

          // Skip the loading
          await container.listen(provider.future, (previous, next) {}).read();

          final sub = container.listen(provider.notifier, (prev, next) {});

          expect(container.read(provider), const AsyncData(1));

          await expectLater(
            sub.read().update((prev) => prev + 1),
            completion(2),
          );
          expect(container.read(provider), const AsyncData(2));
        },
      );

      test(
        'executes immediately with current state if an error is available',
        () async {
          final container = ProviderContainer.test(retry: (_, _) => null);
          final provider = factory.simpleTestProvider<int>(
            (ref, _) => Error.throwWithStackTrace(42, StackTrace.empty),
          );
          var callCount = 0;

          final sub = container.listen(provider.notifier, (prev, next) {});

          expect(
            container.read(provider),
            const AsyncError<int>(42, StackTrace.empty),
          );

          await expectLater(
            sub.read().update((prev) {
              callCount++;
              return prev + 1;
            }),
            throwsA(42),
          );

          expect(callCount, 0);
          expect(
            container.read(provider),
            const AsyncError<int>(42, StackTrace.empty),
          );
        },
      );

      test('awaits the future resolution if in loading state', () async {
        final container = ProviderContainer.test();
        final provider = factory.simpleTestProvider<int>(
          (ref, _) => Stream.value(42),
        );

        final sub = container.listen(provider.notifier, (prev, next) {});

        expect(container.read(provider), const AsyncLoading<int>());

        await expectLater(
          sub.read().update((prev) => prev + 1),
          completion(43),
        );
        expect(container.read(provider), const AsyncData(43));
      });
    });
  });

  group('AutoDispose variant', () {
    test('can watch autoDispose providers', () async {
      final dep = Provider.autoDispose((ref) => 0);
      final provider =
          StreamNotifierProvider.autoDispose<DeferredStreamNotifier<int>, int>(
            () => DeferredStreamNotifier((ref, _) {
              return Stream.value(ref.watch(dep));
            }),
          );
      final container = ProviderContainer.test();

      // Skip the loading
      await container.listen(provider.future, (previous, next) {}).read();

      expect(container.read(provider), const AsyncData(0));
    });
  });
}

@immutable
class Equal<BoxedT> {
  // ignore: prefer_const_constructors_in_immutables
  Equal(this.value);

  final BoxedT value;

  @override
  bool operator ==(Object other) =>
      other is Equal<BoxedT> && other.value == value;

  @override
  int get hashCode => Object.hash(runtimeType, value);
}
