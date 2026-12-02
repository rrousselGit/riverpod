// ignore_for_file: avoid_multiple_declarations_per_line, omit_local_variable_types, prefer_final_locals, use_key_in_widget_constructors

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/* SNIPPET START */
class User {
  late String firstName, lastName;
}

final provider = Provider(
  (ref) => User()
    ..firstName = 'John'
    ..lastName = 'Doe',
);

class ConsumerExample extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // {@template watch}
    // 与其这样写：
    // String name = ref.watch(provider).firstName!;
    // 不如这样写：
    // {@endtemplate}
    String name = ref.watch(provider.select((it) => it.firstName));
    // {@template note}
    // 这样 widget 只会监听 `firstName` 的变化。
    // {@endtemplate}

    return Text('Hello $name');
  }
}
/* SNIPPET END */
