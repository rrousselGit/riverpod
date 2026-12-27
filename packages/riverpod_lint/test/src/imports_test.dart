import 'package:analyzer_plugin/utilities/change_builder/change_builder_core.dart';
import 'package:analyzer_plugin/utilities/change_builder/change_builder_dart.dart';
import 'package:riverpod_lint/src/imports.dart';
import 'package:test/test.dart';

import '../analyzer_test_utils.dart';

const hooksRiverpod = 'hooks_riverpod/hooks_riverpod.dart';
const flutterRiverpod = 'flutter_riverpod/flutter_riverpod.dart';
const riverpodAnnotation = 'riverpod_annotation/riverpod_annotation.dart';
const riverpod = 'riverpod/riverpod.dart';
const flutterHooks = 'flutter_hooks/flutter_hooks.dart';
const cupertinoUi = 'cupertino_ui/cupertino_ui.dart';
const cupertino = 'flutter/cupertino.dart';
const materialUi = 'material_ui/material_ui.dart';
const widgets = 'flutter/widgets.dart';

/// Each import, with the name it gives and the libraries it may come from,
/// from the first one used if already imported to the one imported if none
/// is.
final imports =
    <String, (String, List<String>, String Function(DartFileEditBuilder))>{
      'importRef': (
        'Ref',
        [hooksRiverpod, flutterRiverpod, riverpodAnnotation, riverpod],
        (builder) => builder.importRef(),
      ),
      'importWidgetRef': (
        'WidgetRef',
        [hooksRiverpod, flutterRiverpod],
        (builder) => builder.importWidgetRef(),
      ),
      'importConsumerStatefulWidget': (
        'ConsumerStatefulWidget',
        [hooksRiverpod, flutterRiverpod],
        (builder) => builder.importConsumerStatefulWidget(),
      ),
      'importConsumerWidget': (
        'ConsumerWidget',
        [hooksRiverpod, flutterRiverpod],
        (builder) => builder.importConsumerWidget(),
      ),
      'importConsumerState': (
        'ConsumerState',
        [hooksRiverpod, flutterRiverpod],
        (builder) => builder.importConsumerState(),
      ),
      'importConsumer': (
        'Consumer',
        [hooksRiverpod, flutterRiverpod],
        (builder) => builder.importConsumer(),
      ),
      'importProviderScope': (
        'ProviderScope',
        [hooksRiverpod, flutterRiverpod],
        (builder) => builder.importProviderScope(),
      ),
      'importHookWidget': (
        'HookWidget',
        [flutterHooks],
        (builder) => builder.importHookWidget(),
      ),
      'importHookConsumerWidget': (
        'HookConsumerWidget',
        [hooksRiverpod],
        (builder) => builder.importHookConsumerWidget(),
      ),
      'importStatefulHookConsumerWidget': (
        'StatefulHookConsumerWidget',
        [hooksRiverpod],
        (builder) => builder.importStatefulHookConsumerWidget(),
      ),
      'importDependenciesClass': (
        'Dependencies',
        [riverpodAnnotation],
        (builder) => builder.importDependenciesClass(),
      ),
      'importRiverpod': (
        'riverpod',
        [riverpodAnnotation],
        (builder) => builder.importRiverpod(),
      ),
      'importRiverpodClass': (
        'Riverpod',
        [riverpodAnnotation],
        (builder) => builder.importRiverpodClass(),
      ),
      'importState': (
        'State',
        [cupertinoUi, cupertino, materialUi, widgets],
        (builder) => builder.importState(),
      ),
      'importStatelessWidget': (
        'StatelessWidget',
        [cupertinoUi, cupertino, materialUi, widgets],
        (builder) => builder.importStatelessWidget(),
      ),
      'importStatefulHookWidget': (
        'StatefulHookWidget',
        [cupertinoUi, cupertino, materialUi, widgets],
        (builder) => builder.importStatefulHookWidget(),
      ),
      'importStatefulWidget': (
        'StatefulWidget',
        [cupertinoUi, cupertino, materialUi, widgets],
        (builder) => builder.importStatefulWidget(),
      ),
    };

/// Runs [import] in a library with [source], and returns the name it gives
/// and the source of the libraries it adds imports of.
Future<(String, List<String>)> run(
  String Function(DartFileEditBuilder) import,
  String source,
) async {
  final result = await resolve(
    source,
    fakes: {
      for (final uri in [
        hooksRiverpod,
        flutterRiverpod,
        riverpodAnnotation,
        riverpod,
        flutterHooks,
        cupertinoUi,
        cupertino,
        materialUi,
        widgets,
      ])
        uri: '',
    },
  );
  final builder = ChangeBuilder(session: result.session);
  late String name;
  await builder.addDartFileEdit(result.path, (builder) {
    name = import(builder);
  });

  final edits = builder.sourceChange.edits.expand((file) => file.edits);
  return (
    name,
    [
      for (final edit in edits)
        for (final match in RegExp(
          "import 'package:(.+?)'",
        ).allMatches(edit.replacement))
          match[1]!,
    ],
  );
}

void main() {
  for (final MapEntry(key: method, value: (name, uris, import))
      in imports.entries) {
    group('ImportFix.$method', () {
      test('imports ${uris.last} if no library is imported', () async {
        final (result, imported) = await run(import, '');

        expect(result, name);
        expect(imported, [uris.last]);
      });

      for (final (index, uri) in uris.indexed) {
        test('uses the import of $uri, with its prefix', () async {
          // Libraries after this one are imported too, to check that the
          // first one wins.
          final source = [
            for (final other in uris.skip(index))
              "import 'package:$other' as p${uris.indexOf(other)};",
          ].join('\n');

          final (result, imported) = await run(import, source);

          expect(result, 'p$index.$name');
          expect(imported, isEmpty);
        });
      }

      test('uses an import without a prefix', () async {
        final (result, imported) = await run(
          import,
          "import 'package:${uris.first}';",
        );

        expect(result, name);
        expect(imported, isEmpty);
      });
    });
  }
}
