import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

/* SNIPPET START */
extension DebounceAndCancelExtension on Ref {
  // {@template note}
  /// 等待 [duration]（默认为 500ms），然后返回一个 [http.Client]，
  /// 可以用它发起请求。
  ///
  /// 提供者程序被释放时，该客户端会自动关闭。
  // {@endtemplate}
  Future<http.Client> getDebouncedHttpClient([Duration? duration]) async {
    // {@template didDispose}
    // 首先处理防抖。
    // {@endtemplate}
    var didDispose = false;
    onDispose(() => didDispose = true);

    // {@template delay}
    // 将请求延迟 500ms，等待用户停止刷新。
    // {@endtemplate}
    await Future<void>.delayed(duration ?? const Duration(milliseconds: 500));

    // {@template cancel}
    // 如果提供者程序在延迟期间被释放，说明用户
    // 又刷新了一次。这时抛出异常来取消请求。
    // 在这里使用异常是安全的，因为它会被 Riverpod 捕获。
    // {@endtemplate}
    if (didDispose) {
      throw Exception('Cancelled');
    }

    // {@template client}
    // 现在创建客户端，并在提供者程序被释放时关闭它。
    // {@endtemplate}
    final client = http.Client();
    onDispose(client.close);

    // {@template return}
    // 最后返回客户端，让提供者程序用它发起请求。
    // {@endtemplate}
    return client;
  }
}
