// dart format off

import 'package:flutter_test/flutter_test.dart';
import 'package:riverpod/riverpod.dart';

final provider = Provider((_) => 42);

/* SNIPPET START */
void main() {
  test('Some description', () {
    // {@template container}
    // 为这个测试创建一个 `ProviderContainer`。
    // 不要在测试之间共享 `ProviderContainer`。
    // {@endtemplate}
    final container = ProviderContainer.test();

    // {@template useProvider}
    // TODO: 使用这个容器来测试你的应用。
    // {@endtemplate}
    expect(
      container.read(provider),
      equals('some value'),
    );
  });
}
