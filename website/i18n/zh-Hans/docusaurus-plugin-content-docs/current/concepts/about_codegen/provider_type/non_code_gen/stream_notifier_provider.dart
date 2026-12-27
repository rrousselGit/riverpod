// dart format off
import 'package:flutter_riverpod/flutter_riverpod.dart';

/* SNIPPET START */
final exampleProvider =
    StreamNotifierProvider.autoDispose<ExampleNotifier, String>(() {
  return ExampleNotifier();
});

class ExampleNotifier extends StreamNotifier<String> {
  @override
  Stream<String> build() async* {
    yield 'foo';
  }

  // 在这里添加突变状态的方法
}
