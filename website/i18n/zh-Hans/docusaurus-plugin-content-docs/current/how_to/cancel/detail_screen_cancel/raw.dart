import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import '../detail_screen/codegen.dart';

/* SNIPPET START */
final breweryProvider = FutureProvider.autoDispose<Brewery>((ref) async {
  // {@template client}
  // 使用 package:http 创建一个 HTTP 客户端
  // {@endtemplate}
  final client = http.Client();
  // {@template onDispose}
  // 释放时关闭客户端。
  // 这会取消该客户端上所有未完成的请求。
  // {@endtemplate}
  ref.onDispose(client.close);

  // {@template get}
  // 现在改用客户端发起请求，而不是使用 `get` 函数。
  // {@endtemplate}
  final response = await client.get(
    Uri.https('api.openbrewerydb.org', '/v1/breweries/random'),
  );

  // {@template jsonDecode}
  // 其余代码与之前相同
  // {@endtemplate}
  final json = (jsonDecode(response.body) as List).first as Map;
  return Brewery.fromJson(Map.from(json));
});
/* SNIPPET END */
