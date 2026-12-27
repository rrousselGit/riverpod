// dart format off
// ignore_for_file: use_key_in_widget_constructors

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'fetch_brewery/codegen.dart';

/* SNIPPET START */
class BreweryView extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final brewery = ref.watch(breweryProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Pull to refresh')),
      body: RefreshIndicator(
        // {@template onRefresh}
        // 刷新 `breweryProvider.future` 并返回其结果，
        // 这样刷新指示器就会一直显示，
        // 直到获取到新的啤酒厂数据。
        // {@endtemplate}
        /* highlight-start */
        onRefresh: () => ref.refresh(breweryProvider.future),
        /* highlight-end */
        child: ListView(
          children: [
            Text(brewery.value?.name ?? ''),
          ],
        ),
      ),
    );
  }
}
