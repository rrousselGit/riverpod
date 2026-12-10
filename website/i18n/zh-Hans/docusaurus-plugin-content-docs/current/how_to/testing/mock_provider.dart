// ignore_for_file: unused_local_variable

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'full_widget_test.dart';
import 'provider_to_mock/raw.dart';

void main() {
  testWidgets('Some description', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: YourWidgetYouWantToTest()),
    );
    /* SNIPPET START */
    // {@template container}
    // 在单元测试中，复用之前的 `createContainer` 工具函数。
    // {@endtemplate}
    final container = ProviderContainer.test(
      // {@template providers}
      // 可以指定一组要模拟的提供者程序：
      // {@endtemplate}
      overrides: [
        // {@template exampleProvider}
        // 这里我们模拟的是 `exampleProvider`。
        // {@endtemplate}
        exampleProvider.overrideWith((ref) {
          // {@template note}
          // 这个函数就是提供者程序常见的初始化函数，
          // 通常会在这里调用 `ref.watch` 并返回初始状态。

          // 我们把默认的“Hello world”换成自定义的值。
          // 之后与 `exampleProvider` 交互时，得到的就是这个值。
          // {@endtemplate}
          return 'Hello from tests';
        }),
      ],
    );

    // {@template providerScope}
    // 在 widget 测试中，也可以用 `ProviderScope` 做同样的事：
    // {@endtemplate}
    await tester.pumpWidget(
      ProviderScope(
        // {@template overrides}
        // `ProviderScope` 拥有完全相同的 `overrides` 参数
        // {@endtemplate}
        overrides: [
          // {@template sameAsBefore}
          // 和之前一样
          // {@endtemplate}
          exampleProvider.overrideWith((ref) => 'Hello from tests'),
        ],
        child: const YourWidgetYouWantToTest(),
      ),
    );
    /* SNIPPET END */
  });
}
