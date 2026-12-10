import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'auto_dispose.g.dart';

/* SNIPPET START */
// 自动释放的提供者程序（keepAlive 默认为 false）
@riverpod
String example1(Ref ref) => 'foo';

// 不自动释放的提供者程序
@Riverpod(keepAlive: true)
String example2(Ref ref) => 'foo';
