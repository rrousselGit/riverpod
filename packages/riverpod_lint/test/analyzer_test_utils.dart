import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

import 'package:analyzer/dart/analysis/analysis_context_collection.dart';
import 'package:analyzer/dart/analysis/results.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

/// Resolves [source] as `package:test_lib/main.dart`.
///
/// It can import the packages of this workspace, and [fakes]: the sources
/// of fake libraries, by URI without the `package:` scheme, such as
/// `flutter/widgets.dart`. The package of a fake library replaces the real
/// one of the same name.
Future<ResolvedUnitResult> resolve(
  String source, {
  Map<String, String> fakes = const {},
}) async {
  final directory = Directory.systemTemp.createTempSync('riverpod_lint_test_');
  addTearDown(() => directory.deleteSync(recursive: true));

  void write(String path, String content) {
    File(p.join(directory.path, path))
      ..createSync(recursive: true)
      ..writeAsStringSync(content);
  }

  final configUri = (await Isolate.packageConfig)!;
  final config = jsonDecode(
    File.fromUri(configUri).readAsStringSync(),
  ) as Map<String, Object?>;
  final languageVersion = Platform.version.split('.').take(2).join('.');
  final fakePackages = {
    for (final uri in fakes.keys) uri.split('/').first,
    'test_lib',
  };
  config['packages'] = [
    for (final package
        in (config['packages']! as List).cast<Map<String, Object?>>())
      if (!fakePackages.contains(package['name']))
        {
          ...package,
          'rootUri': configUri
              .resolve(package['rootUri']! as String)
              .toString(),
        },
    for (final name in fakePackages)
      {
        'name': name,
        'rootUri': directory.uri.resolve('$name/').toString(),
        'packageUri': 'lib/',
        'languageVersion': languageVersion,
      },
  ];
  write('.dart_tool/package_config.json', jsonEncode(config));
  write('analysis_options.yaml', '{}');
  for (final MapEntry(key: uri, value: content) in fakes.entries) {
    final [name, ...path] = uri.split('/');
    write(p.joinAll([name, 'lib', ...path]), content);
  }
  final path = p.join(directory.path, 'test_lib', 'lib', 'main.dart');
  write(path, source);

  final collection = AnalysisContextCollection(includedPaths: [directory.path]);
  addTearDown(collection.dispose);

  return await collection.contextFor(path).currentSession.getResolvedUnit(path)
      as ResolvedUnitResult;
}
