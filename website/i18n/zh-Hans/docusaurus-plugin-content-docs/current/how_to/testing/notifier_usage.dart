// dart format off

// ignore_for_file: invalid_use_of_protected_member

import 'package:flutter_test/flutter_test.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'notifier_mock/codegen.dart';

/* SNIPPET START */
void main() {
  test('Some description', () {
    final container = ProviderContainer.test(
      // {@template overrides}
      // 覆盖提供者程序，让它创建我们的模拟通知者程序。
      // {@endtemplate}
      overrides: [myProvider.overrideWith(MyNotifierMock.new)],
    );

    // {@template readNotifier}
    // 然后通过容器获取模拟的通知者程序：
    // {@endtemplate}
    final notifier = container.read(myProvider.notifier);

    // {@template interactNotifier}
    // 接着就可以像使用真实的通知者程序一样与它交互：
    // {@endtemplate}
    notifier.state = 42;
  });
}
