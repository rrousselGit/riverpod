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
      // 等价于 `container.read(provider)`，
      // 但只要 `subscription` 没有被释放，提供者程序就不会被释放。
      // {@endtemplate}
      subscription.read(),
      'Hello world',
    );
    /* SNIPPET END */
  });
}
