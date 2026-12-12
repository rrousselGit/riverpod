import 'package:riverpod/src/common/listenable.dart';
import 'package:riverpod/src/common/result.dart';
import 'package:test/test.dart';

void main() {
  group(r'$Observable', () {
    /// Adds a listener to [observable] that records what it is told in [log],
    /// prefixed with [name].
    void Function() listen(
      $Observable<int> observable,
      List<Object?> log, {
      String name = '',
    }) {
      return observable.addListener(
        (prev, next) => log.add('${name}value $prev $next'),
        onError: (err, stack) => log.add('${name}error $err'),
        onDependencyMayHaveChanged: () => log.add('${name}dependency'),
      );
    }

    group('result', () {
      test('starts unset', () {
        final observable = $Observable<int>();

        expect(observable.result, null);
      });

      test('notifies data with the value of the previous result', () {
        final observable = $Observable<int>();
        final log = <Object?>[];
        listen(observable, log);

        observable.result = $Result.data(1);
        observable.result = $Result.data(2);

        expect(observable.result, $Result.data(2));
        expect(log, ['value null 1', 'value 1 2']);
      });

      test('notifies errors', () {
        final observable = $Observable<int>();
        final log = <Object?>[];
        listen(observable, log);

        observable.result = $Result.data(1);
        observable.result = $Result.error('err', StackTrace.empty);
        observable.result = $Result.data(2);

        expect(log, ['value null 1', 'error err', 'value null 2']);
      });

      test('passes the stack trace of errors', () {
        final observable = $Observable<int>();
        final stackTrace = StackTrace.current;
        StackTrace? notified;
        observable.addListener(
          (prev, next) {},
          onError: (err, stack) => notified = stack,
          onDependencyMayHaveChanged: null,
        );

        observable.result = $Result.error('err', stackTrace);

        expect(notified, same(stackTrace));
      });

      test('does not notify when unset', () {
        final observable = $Observable<int>();
        final log = <Object?>[];
        listen(observable, log);

        observable.result = $Result.data(1);
        observable.result = null;
        observable.result = $Result.data(2);

        expect(observable.result, $Result.data(2));
        expect(log, ['value null 1', 'value null 2']);
      });

      test('notifies errors to listeners without onError', () {
        final observable = $Observable<int>();
        final log = <Object?>[];
        observable.addListener(
          (prev, next) => log.add('value $prev $next'),
          onError: null,
          onDependencyMayHaveChanged: null,
        );
        listen(observable, log);

        observable.result = $Result.error('err', StackTrace.empty);

        expect(log, ['error err']);
      });
    });

    group('requireResult', () {
      test('is the result once set', () {
        final observable = $Observable<int>();

        observable.result = $Result.data(42);

        expect(observable.requireResult, $Result.data(42));
      });

      test('is a StateError when unset', () {
        final observable = $Observable<int>();

        expect(
          observable.requireResult,
          isA<$ResultError<int>>().having(
            (e) => e.error,
            'error',
            isStateError.having(
              (e) => e.message,
              'message',
              'Trying to read an uninitialized value.',
            ),
          ),
        );
      });
    });

    group('setResultAndMaybeNotify', () {
      test('notifies if shouldNotify is true', () {
        final observable = $Observable<int>();
        final log = <Object?>[];
        listen(observable, log);

        observable.setResultAndMaybeNotify($Result.data(1), shouldNotify: true);

        expect(observable.result, $Result.data(1));
        expect(log, ['value null 1']);
      });

      test('only sets the result if shouldNotify is false', () {
        final observable = $Observable<int>();
        final log = <Object?>[];
        listen(observable, log);

        observable.setResultAndMaybeNotify(
          $Result.data(1),
          shouldNotify: false,
        );

        expect(observable.result, $Result.data(1));
        expect(log, isEmpty);

        observable.result = $Result.data(2);

        expect(log, ['value 1 2']);
      });

      test('updates a skipped notification even if shouldNotify is false', () {
        final observable = $Observable<int>();
        final log = <Object?>[];
        observable.result = $Result.data(0);
        listen(observable, log);

        observable.lockNotification();
        observable.result = $Result.data(1);
        observable.setResultAndMaybeNotify(
          $Result.data(2),
          shouldNotify: false,
        );
        observable.unlockNotification();

        expect(observable.result, $Result.data(2));
        expect(log, ['value 0 2']);
      });
    });

    group('lockNotification', () {
      test('delays notifications until unlockNotification', () {
        final observable = $Observable<int>();
        final log = <Object?>[];
        listen(observable, log);

        observable.lockNotification();
        observable.result = $Result.data(1);

        expect(log, isEmpty);
        expect(observable.result, $Result.data(1));

        observable.unlockNotification();

        expect(log, ['value null 1']);
      });

      test('only notifies the last change, from the first previous value', () {
        final observable = $Observable<int>();
        final log = <Object?>[];
        observable.result = $Result.data(0);
        listen(observable, log);

        observable.lockNotification();
        observable.result = $Result.data(1);
        observable.result = $Result.data(2);
        observable.unlockNotification();

        expect(log, ['value 0 2']);
      });

      test('keeps a null previous value', () {
        final observable = $Observable<int>();
        final log = <Object?>[];
        listen(observable, log);

        observable.lockNotification();
        observable.result = $Result.data(1);
        observable.result = $Result.data(2);
        observable.unlockNotification();

        expect(log, ['value null 2']);
      });

      test('notifies an error that came after a value', () {
        final observable = $Observable<int>();
        final log = <Object?>[];
        listen(observable, log);

        observable.lockNotification();
        observable.result = $Result.data(1);
        observable.result = $Result.error('err', StackTrace.empty);
        observable.unlockNotification();

        expect(log, ['error err']);
      });

      test('notifies a value that came after an error', () {
        final observable = $Observable<int>();
        final log = <Object?>[];
        observable.result = $Result.data(0);
        listen(observable, log);

        observable.lockNotification();
        observable.result = $Result.error('err', StackTrace.empty);
        observable.result = $Result.data(1);
        observable.unlockNotification();

        expect(log, ['value null 1']);
      });

      test('notifies nothing if nothing changed', () {
        final observable = $Observable<int>();
        final log = <Object?>[];
        listen(observable, log);

        observable.lockNotification();
        observable.unlockNotification();
        observable.unlockNotification();

        expect(log, isEmpty);

        observable.result = $Result.data(1);

        expect(log, ['value null 1']);
      });

      test('cannot be called twice', () {
        final observable = $Observable<int>();

        observable.lockNotification();

        expect(observable.lockNotification, throwsA(isA<AssertionError>()));
      });
    });

    group('hasSkippedNotification', () {
      test('is false when not locked', () {
        final observable = $Observable<int>();

        observable.result = $Result.data(1);

        expect(observable.hasSkippedNotification, false);
      });

      test('is whether a notification was skipped while locked', () {
        final observable = $Observable<int>();

        observable.lockNotification();

        expect(observable.hasSkippedNotification, false);

        observable.result = $Result.data(1);

        expect(observable.hasSkippedNotification, true);

        observable.unlockNotification();

        expect(observable.hasSkippedNotification, false);
      });

      test('is true for a skipped error', () {
        final observable = $Observable<int>();

        observable.lockNotification();
        observable.result = $Result.error('err', StackTrace.empty);

        expect(observable.hasSkippedNotification, true);
      });
    });

    group('notifyDependencyMayHaveChanged', () {
      test('notifies onDependencyMayHaveChanged', () {
        final observable = $Observable<int>();
        final log = <Object?>[];
        observable.addListener(
          (prev, next) {},
          onError: null,
          onDependencyMayHaveChanged: null,
        );
        listen(observable, log);

        observable.notifyDependencyMayHaveChanged();

        expect(log, ['dependency']);
      });

      test('is not delayed by lockNotification', () {
        final observable = $Observable<int>();
        final log = <Object?>[];
        listen(observable, log);

        observable.lockNotification();
        observable.notifyDependencyMayHaveChanged();

        expect(log, ['dependency']);
      });
    });

    group('addListener', () {
      test('notifies listeners in the order they were added', () {
        final observable = $Observable<int>();
        final log = <Object?>[];
        for (var i = 0; i < 5; i++) {
          listen(observable, log, name: '$i ');
        }

        observable.result = $Result.data(1);

        expect(log, [
          '0 value null 1',
          '1 value null 1',
          '2 value null 1',
          '3 value null 1',
          '4 value null 1',
        ]);
      });

      test('notifies a listener added twice twice', () {
        final observable = $Observable<int>();
        final log = <Object?>[];
        void listener(int? prev, int next) => log.add('value $prev $next');
        observable.addListener(
          listener,
          onError: null,
          onDependencyMayHaveChanged: null,
        );
        final remove = observable.addListener(
          listener,
          onError: null,
          onDependencyMayHaveChanged: null,
        );

        observable.result = $Result.data(1);

        expect(log, ['value null 1', 'value null 1']);

        log.clear();
        remove();
        observable.result = $Result.data(2);

        expect(log, ['value 1 2']);
      });

      test('turns what a listener throws into a StateError', () {
        final observable = $Observable<int>();
        observable.addListener(
          (prev, next) => throw Exception('oops'),
          onError: null,
          onDependencyMayHaveChanged: null,
        );

        expect(
          () => observable.result = $Result.data(1),
          throwsA(
            isStateError.having(
              (e) => e.message,
              'message',
              startsWith(
                'An exception was thrown inside a _ChangeNotifier listener:\n'
                'Exception: oops\n',
              ),
            ),
          ),
        );
      });
    });

    group('removing a listener', () {
      test('stops notifying it', () {
        final observable = $Observable<int>();
        final log = <Object?>[];
        final remove = listen(observable, log);

        observable.result = $Result.data(1);
        remove();
        observable.result = $Result.data(2);

        expect(log, ['value null 1']);
      });

      test('can be done more than once', () {
        final observable = $Observable<int>();
        final log = <Object?>[];
        final remove = listen(observable, log, name: 'a ');
        listen(observable, log, name: 'b ');

        remove();
        remove();
        observable.result = $Result.data(1);

        expect(log, ['b value null 1']);
      });

      for (final count in [2, 3, 4, 5, 8]) {
        for (var removed = 0; removed < count; removed++) {
          test('keeps the order of the others ($removed of $count)', () {
            final observable = $Observable<int>();
            final log = <Object?>[];
            final removers = [
              for (var i = 0; i < count; i++)
                listen(observable, log, name: '$i '),
            ];

            removers[removed]();
            observable.result = $Result.data(1);

            expect(log, [
              for (var i = 0; i < count; i++)
                if (i != removed) '$i value null 1',
            ]);

            log.clear();
            listen(observable, log, name: 'new ');
            observable.result = $Result.data(2);

            expect(log, [
              for (var i = 0; i < count; i++)
                if (i != removed) '$i value 1 2',
              'new value 1 2',
            ]);
          });
        }
      }

      test('keeps notifying the others after removing most', () {
        final observable = $Observable<int>();
        final log = <Object?>[];
        final removers = [
          for (var i = 0; i < 8; i++) listen(observable, log, name: '$i '),
        ];

        for (var i = 0; i < 7; i++) {
          removers[i]();
        }
        observable.result = $Result.data(1);

        expect(log, ['7 value null 1']);
      });

      test('works after all listeners were removed', () {
        final observable = $Observable<int>();
        final log = <Object?>[];
        final remove = listen(observable, log, name: 'a ');

        remove();
        listen(observable, log, name: 'b ');
        observable.result = $Result.data(1);

        expect(log, ['b value null 1']);
      });
    });

    group('during a notification', () {
      test('a removed listener is not notified', () {
        final observable = $Observable<int>();
        final log = <Object?>[];
        late void Function() removeB;
        observable.addListener(
          (prev, next) {
            log.add('a value $prev $next');
            removeB();
          },
          onError: null,
          onDependencyMayHaveChanged: null,
        );
        removeB = listen(observable, log, name: 'b ');
        listen(observable, log, name: 'c ');

        observable.result = $Result.data(1);

        expect(log, ['a value null 1', 'c value null 1']);

        log.clear();
        observable.result = $Result.data(2);

        expect(log, ['a value 1 2', 'c value 1 2']);
      });

      test('an added listener is only notified of later changes', () {
        final observable = $Observable<int>();
        final log = <Object?>[];
        var added = false;
        observable.addListener(
          (prev, next) {
            log.add('a value $prev $next');
            if (added) return;
            added = true;
            listen(observable, log, name: 'b ');
          },
          onError: null,
          onDependencyMayHaveChanged: null,
        );

        observable.result = $Result.data(1);

        expect(log, ['a value null 1']);

        log.clear();
        observable.result = $Result.data(2);

        expect(log, ['a value 1 2', 'b value 1 2']);
      });

      test('a listener removing itself is still notified of nested changes '
          'until the outermost notification ends', () {
        final observable = $Observable<int>();
        final log = <Object?>[];
        late void Function() removeA;
        removeA = observable.addListener(
          (prev, next) {
            log.add('a value $prev $next');
            removeA();
            if (next == 1) observable.result = $Result.data(2);
          },
          onError: null,
          onDependencyMayHaveChanged: null,
        );
        listen(observable, log, name: 'b ');

        observable.result = $Result.data(1);

        expect(log, ['a value null 1', 'b value 1 2', 'b value null 1']);

        log.clear();
        observable.result = $Result.data(3);

        expect(log, ['b value 2 3']);
      });

      for (var removed = 0; removed < 4; removed++) {
        test('removing one listener keeps the order of the others '
            '($removed of 4)', () {
          final observable = $Observable<int>();
          final log = <Object?>[];
          final removers = <void Function()>[];
          removers.add(
            observable.addListener(
              (prev, next) {
                log.add('0 value $prev $next');
                removers[removed]();
              },
              onError: null,
              onDependencyMayHaveChanged: null,
            ),
          );
          for (var i = 1; i < 4; i++) {
            removers.add(listen(observable, log, name: '$i '));
          }

          observable.result = $Result.data(1);

          expect(log, [
            '0 value null 1',
            for (var i = 1; i < 4; i++)
              if (i != removed) '$i value null 1',
          ]);

          log.clear();
          listen(observable, log, name: 'new ');
          observable.result = $Result.data(2);

          expect(log, [
            for (var i = 0; i < 4; i++)
              if (i != removed) '$i value 1 2',
            'new value 1 2',
          ]);
        });
      }

      test('removing adjacent listeners keeps the order of the others', () {
        final observable = $Observable<int>();
        final log = <Object?>[];
        final removers = <void Function()>[];
        removers.add(
          observable.addListener(
            (prev, next) {
              log.add('0 value $prev $next');
              removers[1]();
              removers[2]();
            },
            onError: null,
            onDependencyMayHaveChanged: null,
          ),
        );
        for (var i = 1; i < 8; i++) {
          removers.add(listen(observable, log, name: '$i '));
        }

        observable.result = $Result.data(1);
        log.clear();
        listen(observable, log, name: 'new ');
        observable.result = $Result.data(2);

        expect(log, [
          '0 value 1 2',
          for (var i = 3; i < 8; i++) '$i value 1 2',
          'new value 1 2',
        ]);
      });

      for (final count in [3, 4, 5, 8]) {
        test('removing listeners keeps the order of the others ($count)', () {
          final observable = $Observable<int>();
          final log = <Object?>[];
          final removers = <void Function()>[];
          removers.add(
            observable.addListener(
              (prev, next) {
                log.add('0 value $prev $next');
                // Removes every other listener, itself included.
                for (var i = 0; i < removers.length; i += 2) {
                  removers[i]();
                }
              },
              onError: null,
              onDependencyMayHaveChanged: null,
            ),
          );
          for (var i = 1; i < count; i++) {
            removers.add(listen(observable, log, name: '$i '));
          }

          observable.result = $Result.data(1);

          expect(log, [
            '0 value null 1',
            for (var i = 1; i < count; i += 2) '$i value null 1',
          ]);

          log.clear();
          listen(observable, log, name: 'new ');
          observable.result = $Result.data(2);

          expect(log, [
            for (var i = 1; i < count; i += 2) '$i value 1 2',
            'new value 1 2',
          ]);
        });
      }
    });

    group('dispose', () {
      test('removes the listeners', () {
        final observable = $Observable<int>();
        final log = <Object?>[];
        listen(observable, log);

        observable.dispose();
        observable.result = $Result.data(1);

        expect(log, isEmpty);
      });

      test('prevents adding listeners', () {
        final observable = $Observable<int>();

        observable.dispose();

        expect(
          () => observable.addListener(
            (prev, next) {},
            onError: null,
            onDependencyMayHaveChanged: null,
          ),
          throwsA(isA<AssertionError>()),
        );
      });

      test('cannot be called twice', () {
        final observable = $Observable<int>();

        observable.dispose();

        expect(observable.dispose, throwsA(isA<AssertionError>()));
      });
    });
  });
}
