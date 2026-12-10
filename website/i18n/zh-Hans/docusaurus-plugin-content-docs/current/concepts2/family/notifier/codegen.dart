// ignore_for_file: inference_failure_on_function_invocation, avoid_print

import 'package:dio/dio.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'codegen.g.dart';

class User {
  User();

  factory User.fromJson(_) => User();
}

/* SNIPPET START */
@riverpod
class UserNotifier extends _$UserNotifier {
  @override
  Future<User> build(
    // 使用代码生成时，通知者程序可以在其 `build` 方法上定义参数，
    // 参数数量不限。
    String id,
  ) async {
    final dio = Dio();
    final response = await dio.get('https://api.example.com/users/$id');

    // 生成的类自然可以通过 `this`
    // 访问传给 `build` 方法的参数：
    print(this.id);

    return User.fromJson(response.data);
  }
}
