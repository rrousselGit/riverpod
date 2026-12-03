// ignore_for_file: unnecessary_async

import 'package:hooks_riverpod/hooks_riverpod.dart';

/* SNIPPET START */
// {@template provider}
// 一个预先初始化的提供者程序。
// {@endtemplate}
final exampleProvider = FutureProvider<String>((ref) async => 'Hello world');
/* SNIPPET END */
