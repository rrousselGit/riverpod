// ignore_for_file: inference_failure_on_function_invocation

import 'package:dio/dio.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'codegen.g.dart';

class User {
  User({this.name});
  factory User.fromJson(_) => User();

  final String? name;
}

/* SNIPPET START */
@riverpod
Future<User> user(
  Ref ref,
  // 使用代码生成时，提供者程序可以接收任意数量的参数，
  // 可以是位置参数或命名参数，也可以是必选或可选参数。
  String id,
) async {
  final dio = Dio();
  final response = await dio.get('https://api.example.com/users/$id');

  return User.fromJson(response.data);
}
