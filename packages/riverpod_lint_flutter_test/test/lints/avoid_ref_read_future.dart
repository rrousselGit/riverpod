@TestFor.avoid_ref_read_future
library;

import 'package:flutter/widgets.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../test_annotation.dart';

final provider = FutureProvider((ref) async => 0);
final family = FutureProvider.family<int, int>((ref, id) async => id);
final notifier = AsyncNotifierProvider<Counter, int>(Counter.new);
final syncProvider = Provider((ref) => 0);

class Counter extends AsyncNotifier<int> {
  @override
  Future<int> build() async => 0;
}

/// A `future` that does not come from Riverpod.
class Holder {
  final future = Provider((ref) => 0);
}

Future<void> fromRef(Ref ref) async {
  // ignore: riverpod_lint/avoid_ref_read_future
  await ref.read(provider.future);
  // ignore: riverpod_lint/avoid_ref_read_future
  await ref.read(family(0).future);
  // ignore: riverpod_lint/avoid_ref_read_future
  await ref.read(notifier.future);
  // ignore: riverpod_lint/avoid_ref_read_future
  await ref.read((provider.future));

  ref.read(syncProvider);
  ref.read(notifier.notifier);
  ref.read(Holder().future);
  await ref.watch(provider.future);

  final sub = ref.listen(provider.future, (_, _) {});
  await sub.read();
  sub.close();
}

Future<void> fromContainer(ProviderContainer container) async {
  // ignore: riverpod_lint/avoid_ref_read_future
  await container.read(provider.future);

  container.read(syncProvider);
}

class MyWidget extends ConsumerWidget {
  const MyWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return GestureDetector(
      onTap: () async {
        // ignore: riverpod_lint/avoid_ref_read_future
        await ref.read(provider.future);
      },
    );
  }
}
