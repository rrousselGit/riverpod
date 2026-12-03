import 'dart:math';

import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'auto_dispose.g.dart';

/* SNIPPET START */

// {@template codegen_autoDispose}
// 使用代码生成时，`.autoDispose` 是默认行为
// {@endtemplate}
@riverpod
int diceRoll(Ref ref) {
  // {@template dice}
  // 这个提供者程序是 `.autoDispose` 的，所以不再监听它时，
  // 它当前对外提供的状态会被释放。
  // 之后每次重新监听这个提供者程序，
  // 都会重新掷一次骰子，并对外提供新的结果。
  // {@endtemplate}
  final dice = Random().nextInt(10);
  return dice;
}

@riverpod
int cachedDiceRoll(Ref ref) {
  final coin = Random().nextInt(10);
  if (coin > 5) throw Exception('Way too large.');
  // {@template keepAlive}
  // 上面的条件可能会失败；
  // 如果没有失败，下面这行会让提供者程序保留缓存的状态，
  // 即使已经没有任何监听器。
  // {@endtemplate}
  ref.keepAlive();
  return coin;
}
