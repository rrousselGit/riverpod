// dart format off
import 'package:flutter_riverpod/experimental/persist.dart';
import 'package:path/path.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:riverpod_sqflite/riverpod_sqflite.dart';
import 'package:sqflite/sqflite.dart';

part 'codegen.g.dart';

@riverpod
Future<Storage<String, String>> storage(Ref ref) async {
  // 初始化 SQFlite。`Storage` 实例应在各提供者程序之间共享。
  return JsonSqFliteStorage.open(
    join(await getDatabasesPath(), 'riverpod.db'),
  );
}
