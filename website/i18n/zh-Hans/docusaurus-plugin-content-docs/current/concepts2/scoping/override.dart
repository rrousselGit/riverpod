import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../how_to/cancel/detail_screen/codegen.dart';
import 'usage/codegen.dart';

/* SNIPPET START */
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return ProviderScope(
      overrides: [
        // highlight-next-line
        currentItemIdProvider.overrideWithValue('123'),
      ],
      // 详情页会把 '123' 作为当前条目 ID，
      // 而无需显式传递。
      child: const DetailPageView(),
    );
  }
}
