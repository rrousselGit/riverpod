import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:riverpod/experimental/mutation.dart';

final addTodo = Mutation<void>();

/* SNIPPET START */
class Example extends ConsumerWidget {
  const Example({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // 监听 `addTodo` 突变的当前状态。
    // 监听本身不会产生任何副作用。
    /* highlight-next-line */
    final addTodoState = ref.watch(addTodo);

    return Row(
      children: [
        ElevatedButton(
          style: ButtonStyle(
            // 如果出错，就把按钮显示为红色
            /* highlight-next-line */
            backgroundColor: switch (addTodoState) {
              MutationError() => const WidgetStatePropertyAll(Colors.red),
              _ => null,
            },
          ),
          onPressed: () {
            addTodo.run(ref, (_) async {
              // todo
            });
          },
          child: const Text('Add todo'),
        ),

        // 操作进行中，显示一个进度指示器
        /* highlight-next-line */
        if (addTodoState is MutationPending) ...[
          const SizedBox(width: 8),
          const CircularProgressIndicator(),
        ],
      ],
    );
  }
}
