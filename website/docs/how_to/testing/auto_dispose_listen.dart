// dart format off

import 'package:flutter_test/flutter_test.dart';
import 'package:riverpod/riverpod.dart';

final provider = Provider((_) => 'Hello world');

void main() {
  test('Some description', () {
    final container = ProviderContainer.test();
    /* SNIPPET START */
    final subscription = container.listen<String>(provider, (_, _) {});

    expect(
      // {@template read}
      // Equivalent to `container.read(provider)`
      // But the provider will not be disposed unless "subscription" is disposed.
      // {@endtemplate}
      subscription.read(),
      'Hello world',
    );
    /* SNIPPET END */
  });
}
