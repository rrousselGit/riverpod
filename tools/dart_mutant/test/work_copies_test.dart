import 'dart:convert';
import 'dart:io';

import 'package:dart_mutant/src/io/work_copies.dart';
import 'package:test/test.dart';

void main() {
  late Directory temp;
  late String root;
  late String copy;

  setUp(() {
    temp = Directory(
      Directory.systemTemp
          .createTempSync('dart_mutant_copy_')
          .resolveSymbolicLinksSync(),
    );
    root = '${temp.path}/app';
    copy = '$root/.dart_tool/dart_mutant/work/1';
  });

  tearDown(() => temp.deleteSync(recursive: true));

  void write(String path, [String content = 'x']) => File('$root/$path')
    ..createSync(recursive: true)
    ..writeAsStringSync(content);

  List<String> copied() => [
    for (final entity in Directory(
      copy,
    ).listSync(recursive: true, followLinks: false))
      if (entity is! Directory) entity.path.substring(copy.length + 1),
  ]..sort();

  test('the package is copied without what the tools write, also into a '
      'directory inside it', () {
    for (final path in [
      'pubspec.yaml',
      'lib/a.dart',
      'lib/src/a.g.dart',
      'lib/src/build/builder.dart',
      'test/a_test.dart',
      '.dart_tool/package_config.json',
      '.dart_tool/pub/bin/test/test.snapshot',
      '.fvm/fvm_config.json',
      // Left out.
      '.git/HEAD',
      'build/app.dill',
      'android/app/build/a.apk',
      'coverage/lcov.info',
      'reports/mutation/mutation.json',
      'ios/Pods/Manifest.lock',
      '.dart_tool/dart_mutant/incremental.json',
      '.dart_tool/dart_mutant/work/2/pubspec.yaml',
      '.dart_tool/flutter_build/a',
    ]) {
      write(path, path);
    }
    Directory('$root/empty').createSync();
    copyPackage(root, copy);
    expect(copied(), [
      '.dart_tool/package_config.json',
      '.dart_tool/pub/bin/test/test.snapshot',
      '.fvm/fvm_config.json',
      'lib/a.dart',
      'lib/src/a.g.dart',
      'lib/src/build/builder.dart',
      'pubspec.yaml',
      'test/a_test.dart',
    ]);
    expect(
      File('$copy/lib/src/a.g.dart').readAsStringSync(),
      'lib/src/a.g.dart',
    );
    expect(Directory('$copy/empty').existsSync(), isTrue);
  });

  test('the times of the files are kept: the test runners compare the '
      'pubspec with the package configuration', () {
    write('pubspec.yaml');
    write('.dart_tool/package_config.json');
    final resolved = DateTime(2024, 5, 6, 7, 8, 9);
    final edited = DateTime(2024, 1, 2, 3, 4, 5);
    File('$root/pubspec.yaml').setLastModifiedSync(edited);
    File('$root/.dart_tool/package_config.json').setLastModifiedSync(resolved);
    copyPackage(root, copy);
    expect(File('$copy/pubspec.yaml').lastModifiedSync(), edited);
    expect(
      File('$copy/.dart_tool/package_config.json').lastModifiedSync(),
      resolved,
    );
  });

  test('a link into the package points into the copy, a link out of it '
      'points where it did', () {
    write('lib/a.dart', 'a');
    write('shared/b.dart', 'b');
    File('${temp.path}/outside.dart').writeAsStringSync('outside');
    Directory('${temp.path}/outside').createSync();
    Link('$root/lib/relative.dart').createSync('a.dart');
    Link('$root/lib/absolute.dart').createSync('$root/lib/a.dart');
    Link('$root/lib/shared').createSync('../shared');
    Link('$root/lib/out_relative.dart').createSync('../../outside.dart');
    Link('$root/lib/out_absolute').createSync('${temp.path}/outside');
    Link('$root/lib/broken.dart').createSync('nothing.dart');
    copyPackage(root, copy);

    expect(Link('$copy/lib/relative.dart').targetSync(), 'a.dart');
    expect(Link('$copy/lib/absolute.dart').targetSync(), '$copy/lib/a.dart');
    expect(Link('$copy/lib/shared').targetSync(), '../shared');
    expect(
      Link('$copy/lib/out_relative.dart').targetSync(),
      '${temp.path}/outside.dart',
    );
    expect(Link('$copy/lib/out_absolute').targetSync(), '${temp.path}/outside');
    expect(Link('$copy/lib/broken.dart').targetSync(), 'nothing.dart');

    // What is written through a link into the package stays in the copy.
    File('$copy/lib/absolute.dart').writeAsStringSync('mutant');
    File('$copy/lib/shared/b.dart').writeAsStringSync('mutant');
    expect(File('$root/lib/a.dart').readAsStringSync(), 'a');
    expect(File('$root/shared/b.dart').readAsStringSync(), 'b');
    expect(File('$copy/lib/out_relative.dart').readAsStringSync(), 'outside');
  }, testOn: '!windows');

  test('removeDirectory: with everything in it, and nothing when it is '
      'not there', () {
    write('a/b/c.dart');
    removeDirectory('$root/a');
    expect(Directory('$root/a').existsSync(), isFalse);
    removeDirectory('$root/a');
  });

  test('a copy of a member of a pub workspace is a package of its own, '
      'resolved as the workspace is', () {
    final workspace = temp.path;
    root = '$workspace/packages/app';
    copy = '$root/.dart_tool/dart_mutant/work/1';
    void at(String path, String content) => File('$workspace/$path')
      ..createSync(recursive: true)
      ..writeAsStringSync(content);
    at('pubspec.yaml', 'name: root\nworkspace:\n  - packages/app\n');
    at('pubspec.lock', 'packages: {}\n');
    at(
      '.dart_tool/package_config.json',
      '{"configVersion": 2, "packages": ['
          '{"name": "app", "rootUri": "../packages/app", "packageUri": "lib/"},'
          '{"name": "b", "rootUri": "../packages/b", "packageUri": "lib/"}'
          ']}',
    );
    at('.dart_tool/package_graph.json', '{"roots": ["app"]}');
    at('packages/app/pubspec.yaml', 'name: app\nresolution: workspace\n');
    at('packages/app/lib/a.dart', 'a');
    at(
      'packages/app/.dart_tool/pub/workspace_ref.json',
      '{"workspaceRoot": "../../../.."}',
    );
    final old = DateTime(2020);
    File('$workspace/pubspec.lock').setLastModifiedSync(old);
    File('$root/pubspec.yaml').setLastModifiedSync(old);

    copyPackage(root, copy);
    detachFromWorkspace(root, copy, configDirectory: '$workspace/.dart_tool');

    expect(copied(), [
      '.dart_tool/package_config.json',
      '.dart_tool/package_graph.json',
      'lib/a.dart',
      'pubspec.lock',
      'pubspec.yaml',
    ]);
    expect(File('$copy/pubspec.yaml').readAsStringSync(), 'name: app\n');
    expect(File('$copy/pubspec.lock').readAsStringSync(), 'packages: {}\n');
    expect(
      File('$copy/.dart_tool/package_graph.json').readAsStringSync(),
      '{"roots": ["app"]}',
    );
    final config =
        jsonDecode(
              File('$copy/.dart_tool/package_config.json').readAsStringSync(),
            )
            as Map<String, Object?>;
    expect(
      [
        for (final package in config['packages']! as List<Object?>)
          (package! as Map<String, Object?>)['rootUri'],
      ],
      ['../', Uri.file('$workspace/packages/b').toString()],
    );
    // Newer than the pubspec and the lock file, which keep their times:
    // the packages are resolved.
    final configTime = File(
      '$copy/.dart_tool/package_config.json',
    ).lastModifiedSync();
    for (final name in ['pubspec.yaml', 'pubspec.lock']) {
      final time = File('$copy/$name').lastModifiedSync();
      expect(time, old, reason: name);
      expect(configTime.isAfter(time), isTrue, reason: name);
    }
  });

  test('a copy whose package configuration finds another package in a '
      'copy of it: of a member of a pub workspace, and of a package of its '
      'own', () {
    final workspace = temp.path;
    root = '$workspace/packages/tests';
    copy = '$workspace/copy/tests';
    void at(String path, String content) => File('$workspace/$path')
      ..createSync(recursive: true)
      ..writeAsStringSync(content);
    List<Object?> rootUris() => [
      for (final package
          in (jsonDecode(
                    File(
                      '$copy/.dart_tool/package_config.json',
                    ).readAsStringSync(),
                  )
                  as Map<String, Object?>)['packages']!
              as List<Object?>)
        (package! as Map<String, Object?>)['rootUri'],
    ];
    const packages =
        '{"name": "tests", "rootUri": "../packages/tests"},'
        '{"name": "lint", "rootUri": "../packages/lint"}';
    at('.dart_tool/package_config.json', '{"packages": [$packages]}');
    at('packages/tests/pubspec.yaml', 'name: tests\nresolution: workspace\n');
    at('packages/tests/test/a_test.dart', '');
    final movedTo = {'$workspace/packages/lint': '$workspace/copy/lint'};

    copyPackage(root, copy);
    detachFromWorkspace(
      root,
      copy,
      configDirectory: '$workspace/.dart_tool',
      movedTo: movedTo,
    );
    expect(rootUris(), ['../', Uri.file('$workspace/copy/lint').toString()]);

    // A package of its own: its configuration, with the place of the
    // other package changed.
    removeDirectory(copy);
    at('packages/tests/pubspec.yaml', 'name: tests\n');
    at(
      'packages/tests/.dart_tool/package_config.json',
      '{"packages": [{"name": "tests", "rootUri": "../"},'
          '{"name": "lint", "rootUri": "../../lint"}]}',
    );
    copyPackage(root, copy);
    reresolveCopy(root, copy, movedTo: movedTo);
    expect(rootUris(), ['../', Uri.file('$workspace/copy/lint').toString()]);
  });
}
