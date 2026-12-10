import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'codegen.g.dart';

/* SNIPPET START */
// {@template provider}
// 一个预先初始化的提供者程序。
// {@endtemplate}
@riverpod
Future<String> example(Ref ref) async => 'Hello world';
/* SNIPPET END */
