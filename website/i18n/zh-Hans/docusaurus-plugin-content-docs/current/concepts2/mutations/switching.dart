import 'package:riverpod/experimental/mutation.dart';

class Todo {}

void switching(MutationState<Todo> addTodoState) {
  /* SNIPPET START */
  switch (addTodoState) {
    case MutationIdle():
    // 显示一个添加 todo 的按钮
    case MutationPending():
    // 显示加载指示器
    case MutationError():
    // 显示错误信息
    case MutationSuccess():
    // 显示创建好的 todo
  }
  /* SNIPPET END */
}
