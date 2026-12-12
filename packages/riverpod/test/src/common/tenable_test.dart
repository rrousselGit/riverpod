import 'dart:async';

import 'package:riverpod/src/common/tenable.dart';
import 'package:test/test.dart';

void main() {
  group('FutureOr.then', () {
    test('calls the callback synchronously on a value', () {
      const FutureOr<int> value = 21;

      expect(value.then((value) => value * 2), 42);
    });

    test('returns what the callback returns, futures included', () async {
      const FutureOr<int> value = 21;
      final result = value.then((value) async => value * 2);

      expect(result, isA<Future<int>>());
      expect(await result, 42);
    });

    test('turns what the callback throws on a value into a failed future', () {
      const FutureOr<int> value = 21;
      final result = value.then<int>((value) => throw StateError('error'));

      expect(result, isA<Future<int>>());
      expect(result, throwsA(isStateError));
    });

    test('chains the callback on a future', () async {
      final FutureOr<int> value = Future.value(21);
      final result = value.then((value) => value * 2);

      expect(result, isA<Future<int>>());
      expect(await result, 42);
    });

    test('fails with what the callback throws on a future', () {
      final FutureOr<int> value = Future.value(21);

      expect(
        value.then<int>((value) => throw StateError('error')),
        throwsA(isStateError),
      );
    });

    test('does not call the callback when the future fails', () async {
      final FutureOr<int> value = Future.error(StateError('error'));
      var called = false;

      await expectLater(
        value.then((value) => called = true),
        throwsA(isStateError),
      );
      expect(called, false);
    });
  });
}
