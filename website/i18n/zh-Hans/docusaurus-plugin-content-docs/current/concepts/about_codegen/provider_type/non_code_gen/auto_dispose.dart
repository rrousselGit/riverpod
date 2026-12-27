import 'package:flutter_riverpod/flutter_riverpod.dart';

/* SNIPPET START */
// 自动释放的提供者程序
final example1Provider = Provider.autoDispose<String>((ref) {
  return 'foo';
});

// 不自动释放的提供者程序
final example2Provider = Provider<String>((ref) {
  return 'foo';
});
