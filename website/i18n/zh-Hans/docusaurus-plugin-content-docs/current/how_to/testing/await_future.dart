// ignore_for_file: unnecessary_async

import 'package:flutter_test/flutter_test.dart';
import 'package:riverpod/riverpod.dart';

final provider = FutureProvider((_) async => 42);

void main() {
  test('Some description', () async {
    // 为这个测试创建一个 `ProviderContainer`。
    // 不要在测试之间共享 `ProviderContainer`。
    final container = ProviderContainer.test();

    /* SNIPPET START */
    // {@template note}
    // TODO: 使用这个容器来测试你的应用。
    // 我们的断言是异步的，所以应该使用 `expectLater`
    // {@endtemplate}
    await expectLater(
      // {@template read}
      // 这里读取的是 `provider.future` 而不是 `provider`。
      // 异步提供者程序支持这种写法，它会返回一个 future，
      // 该 future 会以提供者程序的值完成。
      // {@endtemplate}
      container.read(provider.future),
      // {@template completion}
      // 可以验证该 future 是否以预期的值完成。
      // 对于错误，则可以改用 `throwsA`。
      // {@endtemplate}
      completion('some value'),
    );
    /* SNIPPET END */
  });
}
