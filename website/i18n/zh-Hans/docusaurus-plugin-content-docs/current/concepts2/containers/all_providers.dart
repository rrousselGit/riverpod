// ignore_for_file: avoid_print

import 'package:riverpod/riverpod.dart';

final container = ProviderContainer();

void main() {
  /* SNIPPET START */
  final foo = Provider((ref) => 0);
  final bar = Provider((ref) => 1);

  // 读取提供者程序，使其处于活跃状态
  container.read(foo);
  container.read(bar);

  // 打印 (foo, bar)
  print(container.allProviders());
  /* SNIPPET END */
}
