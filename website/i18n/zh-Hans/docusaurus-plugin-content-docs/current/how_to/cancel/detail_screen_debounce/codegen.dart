import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../detail_screen/codegen.dart';

part 'codegen.g.dart';

/* SNIPPET START */
@riverpod
Future<Brewery> brewery(Ref ref) async {
  // {@template didDispose}
  // 记录提供者程序当前是否已被释放。
  // {@endtemplate}
  var didDispose = false;
  ref.onDispose(() => didDispose = true);

  // {@template delayed}
  // 将请求延迟 500ms，等待用户停止刷新。
  // {@endtemplate}
  await Future<void>.delayed(const Duration(milliseconds: 500));

  // {@template cancelled}
  // 如果提供者程序在延迟期间被释放，说明用户
  // 又刷新了一次。这时抛出异常来取消请求。
  // 在这里使用异常是安全的，因为它会被 Riverpod 捕获。
  // {@endtemplate}
  if (didDispose) {
    throw Exception('Cancelled');
  }

  // {@template http}
  // 以下代码与上一个代码片段相同
  // {@endtemplate}
  final client = http.Client();
  ref.onDispose(client.close);

  final response = await client.get(
    Uri.https('api.openbrewerydb.org', '/v1/breweries/random'),
  );

  final json = (jsonDecode(response.body) as List).first as Map;
  return Brewery.fromJson(Map.from(json));
}
/* SNIPPET END */
