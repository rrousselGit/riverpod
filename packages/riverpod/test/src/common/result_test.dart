import 'package:riverpod/misc.dart';
import 'package:riverpod/src/common/result.dart';
import 'package:test/test.dart';

void main() {
  group('Result.guard', () {
    test('returns the value of the callback', () {
      expect($Result.guard(() => 42), $Result.data(42));
    });

    test('catches what the callback throws, with its stack trace', () {
      final stackTrace = StackTrace.current;

      expect(
        $Result.guard<int>(
          () => Error.throwWithStackTrace('error', stackTrace),
        ),
        $Result<int>.error('error', stackTrace),
      );
    });
  });

  group('Result.data', () {
    test('exposes the value and no error', () {
      final result = $Result.data(42);

      expect(result.hasData, true);
      expect(result.hasError, false);
      expect(result.value, 42);
      expect(result.valueOrProviderException, 42);
      expect(result.valueOrRawException, 42);
      expect(result.error, null);
      expect(result.stackTrace, null);
    });

    test('is not equal to a result of another type', () {
      expect($Result<int>.data(42), isNot($Result<num>.data(42)));
    });

    test('implements hashCode/==', () {
      expect($Result.data(42), $Result.data(42));
      expect($Result.data(42), isNot($Result.data(21)));

      expect($Result.data(42).hashCode, $Result.data(42).hashCode);
      expect($Result.data(42).hashCode, isNot($Result.data(21).hashCode));
    });
  });

  group('Result.error', () {
    test('exposes the error and no value', () {
      final stackTrace = StackTrace.current;
      final result = $Result<int>.error('error', stackTrace);

      expect(result.hasData, false);
      expect(result.hasError, true);
      expect(result.value, null);
      expect(result.error, 'error');
      expect(result.stackTrace, stackTrace);
    });

    test('valueOrRawException throws the error with its stack trace', () {
      final stackTrace = StackTrace.current;
      final result = $Result<int>.error('error', stackTrace);

      try {
        result.valueOrRawException;
        fail('did not throw');
      } catch (err, stack) {
        expect(err, 'error');
        expect(stack, stackTrace);
      }
    });

    test('valueOrProviderException wraps the error in a ProviderException', () {
      final stackTrace = StackTrace.current;
      final result = $Result<int>.error('error', stackTrace);

      expect(
        () => result.valueOrProviderException,
        throwsA(
          isA<ProviderException>()
              .having((e) => e.exception, 'exception', 'error')
              .having((e) => e.stackTrace, 'stackTrace', stackTrace),
        ),
      );
    });

    test('is not equal to a result of another type or stack trace', () {
      expect(
        $Result<int>.error(42, StackTrace.empty),
        isNot($Result<num>.error(42, StackTrace.empty)),
      );
      expect(
        $Result<int>.error(42, StackTrace.empty),
        isNot($Result<int>.error(42, StackTrace.current)),
      );
    });

    test('implements hashCode/==', () {
      expect(
        $Result<int>.error(42, StackTrace.empty),
        $Result<int>.error(42, StackTrace.empty),
      );
      expect(
        $Result<int>.error(42, StackTrace.empty),
        isNot($Result<int>.error(21, StackTrace.empty)),
      );

      expect(
        $Result<int>.error(42, StackTrace.empty).hashCode,
        $Result<int>.error(42, StackTrace.empty).hashCode,
      );
      expect(
        $Result<int>.error(42, StackTrace.empty).hashCode,
        isNot($Result<int>.error(21, StackTrace.empty).hashCode),
      );
    });
  });
}
