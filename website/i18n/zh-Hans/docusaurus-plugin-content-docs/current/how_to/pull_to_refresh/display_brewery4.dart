// ignore_for_file: use_key_in_widget_constructors

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'brewery/codegen.dart';
import 'fetch_brewery/codegen.dart';

/* SNIPPET START */
class BreweryView extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final brewery = ref.watch(breweryProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Pull to refresh')),
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(breweryProvider.future),
        child: ListView(
          children: [
            switch (brewery) {
              // {@template data}
              // 如果有数据，就显示出来。
              // 注意，刷新期间数据依然可用。
              // {@endtemplate}
              AsyncValue<Brewery>(:final value?) => Text(value.name),
              // {@template error}
              // 出现了错误，于是渲染错误信息。
              // {@endtemplate}
              AsyncValue(:final error?) => Text('Error: $error'),
              // {@template loading}
              // 既没有数据也没有错误，说明处于加载状态。
              // {@endtemplate}
              _ => const CircularProgressIndicator(),
            },
          ],
        ),
      ),
    );
  }
}
