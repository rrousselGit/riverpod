// ignore_for_file: unused_local_variable, avoid_multiple_declarations_per_line

import 'package:flutter_riverpod/flutter_riverpod.dart';

class User {
  late String firstName, lastName;
}

final userProvider = FutureProvider(
  (ref) => User()
    ..firstName = 'John'
    ..lastName = 'Doe',
);
/* SNIPPET START */
final provider = FutureProvider((ref) async {
  // {@template watch}
  // 等待用户数据可用，并且只监听 `firstName` 属性
  // {@endtemplate}
  final firstName = await ref.watch(
    userProvider.selectAsync((it) => it.firstName),
  );

  // {@template todo}
  // TODO 使用 `firstName` 获取其他数据
  // {@endtemplate}
});
/* SNIPPET END */
