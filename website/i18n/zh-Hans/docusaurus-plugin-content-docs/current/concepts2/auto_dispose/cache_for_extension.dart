import 'dart:async';

import 'package:hooks_riverpod/hooks_riverpod.dart';

/* SNIPPET START */
extension CacheForExtension on Ref {
  // {@template cacheFor}
  /// 让提供者程序保持存活 [duration] 时长。
  // {@endtemplate}
  void cacheFor(Duration duration) {
    // {@template keepAlive}
    // 立即阻止状态被销毁。
    // {@endtemplate}
    final link = keepAlive();
    // {@template timer}
    // 经过 duration 后，重新启用自动释放。
    // {@endtemplate}
    final timer = Timer(duration, link.close);

    // {@template onDispose}
    // 可选：当提供者程序被重新计算时（例如通过 `ref.watch`），
    // 取消尚未触发的计时器。
    // {@endtemplate}
    onDispose(timer.cancel);
  }
}
