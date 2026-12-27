// ignore_for_file: avoid_print

/* SNIPPET START */

import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'main.g.dart';

// {@template helloWorld}
// 我们创建一个“提供者程序”，它会存储一个值（这里是 "Hello world"）。
// 用了提供者程序，就可以模拟或覆盖它对外提供的值。
// {@endtemplate}
@riverpod
String helloWorld(Ref ref) {
  return 'Hello world';
}

void main() {
  // {@template container}
  // 这个对象用于存储我们所有提供者程序的状态。
  // {@endtemplate}
  final container = ProviderContainer();

  // {@template value}
  // 借助 `container`，我们可以读取提供者程序。
  // {@endtemplate}
  final value = container.read(helloWorldProvider);

  print(value); // Hello world
}
