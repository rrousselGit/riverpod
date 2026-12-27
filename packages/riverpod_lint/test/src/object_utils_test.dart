import 'package:riverpod_lint/src/object_utils.dart';
import 'package:test/test.dart';

void main() {
  group('ObjectUtils', () {
    test('safeCast returns the value if it has the type, null otherwise', () {
      expect(42.safeCast<int>(), 42);
      expect(42.safeCast<num>(), 42);
      expect(42.safeCast<String>(), isNull);
      expect(null.safeCast<int>(), isNull);
    });

    test('let calls the callback with non-null values', () {
      expect(21.let((value) => value * 2), 42);
      expect((null as int?).let((value) => value * 2), isNull);
    });

    test('let returns null without a callback', () {
      expect(42.let<int>(null), isNull);
    });
  });
}
