import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../old_lifecycles_final/old_lifecycles_final.dart';

part 'old_lifecycles.g.dart';

/* SNIPPET START */
@riverpod
class MyNotifier extends _$MyNotifier {
  @override
  int build() {
    // {@template period}
    // 直接在这里集中读写代码即可
    // {@endtemplate}
    final period = ref.watch(durationProvider);
    final timer = Timer.periodic(period, (t) => update());
    ref.onDispose(timer.cancel);

    return 0;
  }

  Future<void> update() async {
    await ref.read(repositoryProvider).update(state + 1);
    // {@template update}
    // `mounted` 已经不存在了！
    state++; // 这里可能会抛出异常。
    // {@endtemplate}
  }
}
