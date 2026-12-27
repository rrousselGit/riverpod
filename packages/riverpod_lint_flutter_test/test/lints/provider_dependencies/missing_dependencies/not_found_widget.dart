@TestFor.provider_dependencies
library;

import 'package:flutter/widgets.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:riverpod_annotation/experimental/scope.dart';
// Imported up front so that the goldens do not show the fixes adding it.
// ignore: unused_import
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../test_annotation.dart';
import 'widgets.dart';

@Dependencies([dep])
class NotFoundWidget extends ConsumerStatefulWidget {
  @override
  _NotFoundWidgetState createState() => _NotFoundWidgetState();
}

class _NotFoundWidgetState extends ConsumerState<ConsumerStatefulWidget> {
  @override
  Widget build(BuildContext context) {
    ref.watch(depProvider);
    return const Placeholder();
  }
}
