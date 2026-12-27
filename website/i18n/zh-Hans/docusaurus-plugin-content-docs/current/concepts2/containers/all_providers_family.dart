// ignore_for_file: avoid_print

import 'package:riverpod/riverpod.dart';

final container = ProviderContainer();

void main() {
  /* SNIPPET START */
  final foo = Provider.family<int, int>((ref, id) => id);
  final bar = Provider((ref) => 0);

  // 读取提供者程序，使其处于活跃状态
  container.read(foo(0));
  container.read(foo(1));
  container.read(bar);

  // 打印 (foo(0), foo(1))
  print(container.allProviders(family: foo));
  /* SNIPPET END */
}
