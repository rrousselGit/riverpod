import 'dart:io';
import 'dart:isolate';

import 'package:riverpod/src/common/internal_lints.dart';
import 'package:test/test.dart';

void main() {
  group('Public', () {
    // The libraries that show_all_public_api expects to export the annotated
    // elements.
    final targets = {
      'publicInCodegen': [publicInCodegen],
      'publicInMisc': [publicInMisc],
      'publicInLegacy': [publicInLegacy],
      'publicInPersist': [publicInPersist],
      'publicInMutations': [publicInMutations],
      'publicInDevtools': [publicInDevtools],
      'publicInRiverpodAndCodegen': publicInRiverpodAndCodegen.public,
    };

    for (final MapEntry(key: name, value: publics) in targets.entries) {
      test('$name targets libraries that exist', () async {
        for (final public in publics) {
          final package = public.packageName ?? 'riverpod';
          final uri = Uri.parse('package:$package/${public.library}.dart');
          final file = await Isolate.resolvePackageUri(uri);

          expect(file, isNotNull, reason: '$uri');
          expect(File.fromUri(file!).existsSync(), true, reason: '$uri');
        }
      });
    }
  });
}
