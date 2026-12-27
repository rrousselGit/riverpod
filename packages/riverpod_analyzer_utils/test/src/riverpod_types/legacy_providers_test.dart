// Resolving the sources takes a while, even more so with coverage.
@Timeout.factor(4)
library;

import 'package:build/build.dart';
import 'package:build_test/build_test.dart';
import 'package:riverpod_analyzer_utils/riverpod_analyzer_utils.dart';
import 'package:test/test.dart';

void main() {
  group('changeNotifierType', () {
    /// Whether a subclass of the `ChangeNotifier` of [package] matches.
    Future<bool> matches(String package) {
      return resolveSources(
        {
          'riverpod_analyzer_utils|test/main.dart':
              '''
import 'package:$package/notifier.dart';

class MyNotifier extends ChangeNotifier {}
''',
          '$package|lib/notifier.dart': 'class ChangeNotifier {}',
        },
        (resolver) async {
          final library = await resolver.libraryFor(
            AssetId.parse('riverpod_analyzer_utils|test/main.dart'),
          );
          final element = library.classes.single;

          return changeNotifierType.isAssignableFromType(element.thisType);
        },
      );
    }

    test('matches the ChangeNotifier of Flutter', () async {
      expect(await matches('flutter'), true);
    });

    test('matches the ChangeNotifier of package:listen, where recent versions '
        'of Flutter declare it', () async {
      expect(await matches('listen'), true);
    });

    test('does not match the ChangeNotifier of another package', () async {
      expect(await matches('another'), false);
    });
  });
}
