// ignore_for_file: invalid_use_of_visible_for_testing_member, unused_local_variable

import 'package:flutter_riverpod/experimental/persist.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'storage/codegen.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) => const Placeholder();
}

void main() {
  /* SNIPPET START */
  testWidgets('Widget test example', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          // 覆盖 `storageProvider`，
          // 让应用使用内存存储。
          storageProvider.overrideWith((ref) {
            // 创建一个内存存储。
            final storage = Storage<String, String>.inMemory();
            // 用一些数据初始化它。
            storage.write(
              'todo_list',
              '{"task": "Eat a cookie"}',
              const StorageOptions(),
            );

            return storage;
          }),
        ],
        child: const MyApp(),
      ),
    );
  });

  test('Pure dart example', () {
    final container = ProviderContainer.test(
      // 与上面一样，覆盖 `storageProvider`
      overrides: [
        storageProvider.overrideWith(
          (ref) => Storage<String, String>.inMemory(),
        ),
      ],
    );

    // TODO：使用 container 手动与提供者程序交互。
  });
  /* SNIPPET END */
}
