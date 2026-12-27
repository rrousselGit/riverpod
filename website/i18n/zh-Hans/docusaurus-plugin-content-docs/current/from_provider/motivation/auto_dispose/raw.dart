import 'dart:math';

import 'package:riverpod/riverpod.dart';

/* SNIPPET START */

final diceRollProvider = Provider.autoDispose((ref) {
  // {@template dice}
  // 这个提供者程序是 `.autoDispose` 的，所以不再监听它时，
  // 它当前对外提供的状态会被释放。
  // 之后每次重新监听这个提供者程序，
  // 都会重新掷一次骰子，并对外提供新的结果。
  // {@endtemplate}
  final dice = Random().nextInt(10);
  return dice.isEven;
});

final cachedDiceRollProvider = Provider.autoDispose((ref) {
  final coin = Random().nextInt(10);
  if (coin > 5) throw Exception('Way too large.');
  // {@template keepAlive}
  // 上面的条件可能会失败；
  // 如果没有失败，下面这行会让提供者程序保留缓存的状态，
  // 即使已经没有任何监听器。
  // {@endtemplate}
  ref.keepAlive();
  return coin.isEven;
});
