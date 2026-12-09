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

  group('copyWorkspacePackage', () {
    late String workspace;
    late String member;
    late String mirror;

    void put(String path, [String content = 'x']) => File('$workspace/$path')
      ..createSync(recursive: true)
      ..writeAsStringSync(content);

    setUp(() {
      workspace = '${temp.path}/all';
      member = '$workspace/packages/app';
      mirror = '$member/.dart_tool/dart_mutant/work/1';
      for (final path in [
        'pubspec.yaml',
        'pubspec.lock',
        'README.md',
        '.dart_tool/package_config.json',
        '.dart_tool/pub/bin/test/test.snapshot',
        '.dart_tool/build/cache',
        '.git/HEAD',
        'build/app.dill',
        'tools/tool/lib/tool.dart',
        'packages/other/lib/other.dart',
        'packages/app/pubspec.yaml',
        'packages/app/lib/a.dart',
        'packages/app/.dart_tool/pub/workspace_ref.json',
        'packages/app/.dart_tool/dart_mutant/incremental.json',
        'packages/app/build/a',
      ]) {
        put(path, path);
      }
    });

    test('the package is copied at its place; the files of the workspace '
        'that say how it is resolved are copied, the rest is linked', () {
      expect(
        copyWorkspacePackage(workspace, member, mirror),
        '$mirror/packages/app',
      );
      List<String> names(String path) => [
        for (final entity in Directory(
          '$mirror/$path',
        ).listSync(followLinks: false))
          '${entity.path.substring(mirror.length + 1)}'
              '${entity is Link ? ' -> ${entity.targetSync()}' : ''}',
      ]..sort();

      expect(names(''), [
        '.dart_tool',
        'README.md -> $workspace/README.md',
        'packages',
        'pubspec.lock',
        'pubspec.yaml',
        'tools -> $workspace/tools',
      ]);
      expect(names('.dart_tool'), [
        '.dart_tool/package_config.json',
        '.dart_tool/pub -> $workspace/.dart_tool/pub',
      ]);
      expect(names('packages'), [
        'packages/app',
        'packages/other -> $workspace/packages/other',
      ]);
      // As copyPackage leaves it.
      expect(names('packages/app'), [
        'packages/app/.dart_tool',
        'packages/app/lib',
        'packages/app/pubspec.yaml',
      ]);
      expect(names('packages/app/.dart_tool'), ['packages/app/.dart_tool/pub']);

      // A mutant in the copy is not one in the package.
      File('$mirror/packages/app/lib/a.dart').writeAsStringSync('mutant');
      expect(File('$member/lib/a.dart').readAsStringSync(), isNot('mutant'));
    });

    test('another package of the workspace is copied as well, at its '
        'place: the one with the tests', () {
      put('tools/tool/.dart_tool/dart_mutant/incremental.json');
      expect(
        copyWorkspacePackage(
          workspace,
          member,
          mirror,
          also: ['$workspace/tools/tool', '$workspace/packages/other'],
        ),
        '$mirror/packages/app',
      );
      for (final path in ['tools', 'tools/tool', 'packages/other']) {
        expect(
          FileSystemEntity.typeSync('$mirror/$path', followLinks: false),
          FileSystemEntityType.directory,
        );
      }
      File('$mirror/tools/tool/lib/tool.dart').writeAsStringSync('changed');
      File(
        '$mirror/packages/other/lib/other.dart',
      ).writeAsStringSync('changed');
      expect(
        File('$workspace/tools/tool/lib/tool.dart').readAsStringSync(),
        'tools/tool/lib/tool.dart',
      );
      expect(
        File('$workspace/packages/other/lib/other.dart').readAsStringSync(),
        'packages/other/lib/other.dart',
      );
      // As copyPackage leaves it.
      expect(
        Directory('$mirror/tools/tool/.dart_tool/dart_mutant').existsSync(),
        isFalse,
      );
    });

    test('the times of the copied files of the workspace are kept', () {
      final resolved = DateTime(2024, 5, 6, 7, 8, 9);
      final edited = DateTime(2024, 1, 2, 3, 4, 5);
      File('$workspace/pubspec.lock').setLastModifiedSync(edited);
      File(
        '$workspace/.dart_tool/package_config.json',
      ).setLastModifiedSync(resolved);
      copyWorkspacePackage(workspace, member, mirror);
      expect(File('$mirror/pubspec.lock').lastModifiedSync(), edited);
      expect(
        File('$mirror/.dart_tool/package_config.json').lastModifiedSync(),
        resolved,
      );
    });

    test('a package directly in the workspace, and removing the copy leaves '
        'what it links to', () {
      put('app/lib/a.dart');
      final direct = '$workspace/app';
      final mirror = '$direct/.dart_tool/dart_mutant/work/1';
      expect(copyWorkspacePackage(workspace, direct, mirror), '$mirror/app');
      expect(File('$mirror/app/lib/a.dart').existsSync(), isTrue);
      expect(Link('$mirror/packages').targetSync(), '$workspace/packages');
      removeDirectory(mirror);
      expect(
        File('$workspace/packages/other/lib/other.dart').existsSync(),
        isTrue,
      );
    });
  }, testOn: '!windows');

  test('removeDirectory: with everything in it, and nothing when it is '
      'not there', () {
    write('a/b/c.dart');
    removeDirectory('$root/a');
    expect(Directory('$root/a').existsSync(), isFalse);
    removeDirectory('$root/a');
  });
}
