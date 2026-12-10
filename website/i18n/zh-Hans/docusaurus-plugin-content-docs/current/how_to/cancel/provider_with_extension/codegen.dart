import 'dart:convert';

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../detail_screen/codegen.dart';
import '../extension.dart';

part 'codegen.g.dart';

/* SNIPPET START */
@riverpod
Future<Brewery> brewery(Ref ref) async {
  // {@template client}
  // 使用之前创建的扩展获取一个 HTTP 客户端。
  // {@endtemplate}
  final client = await ref.getDebouncedHttpClient();

  // {@template get}
  // 现在改用客户端发起请求，而不是使用 `get` 函数。
  // 这样请求自然就带有防抖，并且在用户离开页面时
  // 会被取消。
  // {@endtemplate}
  final response = await client.get(
    Uri.https('api.openbrewerydb.org', '/v1/breweries/random'),
  );

  final json = (jsonDecode(response.body) as List).first as Map;
  return Brewery.fromJson(Map.from(json));
}
/* SNIPPET END */
