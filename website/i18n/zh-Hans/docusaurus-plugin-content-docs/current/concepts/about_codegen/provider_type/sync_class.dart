import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'sync_class.g.dart';

/* SNIPPET START */
@riverpod
class Example extends _$Example {
  @override
  String build() {
    return 'foo';
  }

  // 在这里添加突变状态的方法
}
