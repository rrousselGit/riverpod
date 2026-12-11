// dart format off
// ignore_for_file: unused_local_variable

import 'package:http/http.dart' as http;
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'codegen.g.dart';

/* SNIPPET START */
@riverpod
Future<String> example(Ref ref) async {
  final response = await http.get(Uri.parse('https://example.com'));
  // {@template keepAlive}
  // 只有在请求成功完成后，才让提供者程序保持存活。
  // 如果请求失败（抛出了异常），那么当提供者程序不再被监听时，
  // 其状态就会被销毁。
  // {@endtemplate}
  final link = ref.keepAlive();

  // {@template closeLink}
  // 可以通过 `link` 恢复自动释放行为：
  // {@endtemplate}
  // link.close();

  return response.body;
}
