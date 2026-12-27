// dart format off
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'family_class.g.dart';

/* SNIPPET START */
@riverpod
class Example extends _$Example {
  @override
  String build(
    int param1, {
    String param2 = 'foo',
  }) {
    return 'Hello $param1 & $param2';
  }

  // 在这里添加突变状态的方法
}
