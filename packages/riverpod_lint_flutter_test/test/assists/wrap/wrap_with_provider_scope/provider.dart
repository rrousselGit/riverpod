@TestFor.wrap_with_provider_scope
library;

import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';
// Imported up front so that the goldens do not show the assists adding it.
// ignore: unused_import
import 'package:material_ui/material_ui.dart' as material;

import '../../../test_annotation.dart';

// Regression test for https://github.com/rrousselGit/riverpod/discussions/2168#discussioncomment-4957220
final provider = Provider((ref) {
  final VoidCallback? onSaved = null;
  onSaved?.call();
});
