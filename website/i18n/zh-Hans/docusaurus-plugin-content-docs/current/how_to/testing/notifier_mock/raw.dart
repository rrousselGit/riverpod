// dart format off

import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:mockito/mockito.dart';

/* SNIPPET START */
class MyNotifier extends Notifier<int> {
  @override
  int build() => throw UnimplementedError();
}

// {@template mock}
// 模拟类需要继承你的通知者程序
// 所继承的那个 `Notifier` 基类
// {@endtemplate}
class MyNotifierMock extends Notifier<int> with Mock implements MyNotifier {}
/* SNIPPET END */
