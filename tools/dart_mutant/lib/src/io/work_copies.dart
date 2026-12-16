import 'dart:io';

import 'package:path/path.dart' as p;

import '../parallel.dart';

/// Copies the package in [root] to [destination] (both absolute, [root]
/// without symbolic links), without what [skippedInCopy] leaves out.
///
/// The times of the files are kept: `dart test` and `flutter test` compare
/// the time of `pubspec.yaml` and `pubspec.lock` with the time of
/// `.dart_tool/package_config.json` to decide whether the packages are still
/// resolved, and a copy whose files are all from now can look unresolved.
///
/// A symbolic link is copied as a link: one that points into the package
/// points into the copy, one that points outside points at the same place.
void copyPackage(String root, String destination) {
  void visit(Directory from, String to, String prefix) {
    Directory(to).createSync(recursive: true);
    for (final entity in from.listSync(followLinks: false)) {
      final name = p.basename(entity.path);
      final path = '$prefix$name';
      final target = p.join(to, name);
      if (entity is Link) {
        final link = entity.targetSync();
        final absolute = p.normalize(p.join(from.path, link));
        final inside = absolute == root || p.isWithin(root, absolute);
        Link(target).createSync(
          p.isRelative(link)
              // The same place outside the package, or the same file of
              // the copy.
              ? (inside ? link : absolute)
              // An absolute link into the package would make the copy read
              // the package's file, where no mutant is.
              : (inside
                    ? p.join(destination, p.relative(absolute, from: root))
                    : link),
        );
      } else if (entity is Directory) {
        if (!skippedInCopy(path)) {
          visit(entity, target, '$path/');
        }
      } else if (entity is File) {
        entity.copySync(target);
        File(target).setLastModifiedSync(entity.lastModifiedSync());
      }
    }
  }

  visit(Directory(root), destination, '');
}

/// Makes the copy in [destination] of [root], a member of a pub workspace
/// whose package configuration is in [configDirectory] (all absolute,
/// without symbolic links), a package of its own, resolved as the
/// workspace is: its pubspec without `resolution: workspace`
/// ([standalonePubspec]), the lock file and the package graph of the
/// workspace, and a package configuration that finds the package in the copy
/// ([copyPackageConfig]).
///
/// The configuration is written last, so that it is newer than the pubspec
/// and the lock file: the packages are then resolved for `dart test`.
/// [movedTo] is given to [copyPackageConfig].
void detachFromWorkspace(
  String root,
  String destination, {
  required String configDirectory,
  Map<String, String> movedTo = const {},
}) {
  final pubspec = File(p.join(root, 'pubspec.yaml'));
  File(p.join(destination, 'pubspec.yaml'))
    ..writeAsStringSync(standalonePubspec(pubspec.readAsStringSync()))
    ..setLastModifiedSync(pubspec.lastModifiedSync());
  final lock = File(p.join(p.dirname(configDirectory), 'pubspec.lock'));
  if (lock.existsSync()) {
    final target = p.join(destination, 'pubspec.lock');
    lock.copySync(target);
    File(target).setLastModifiedSync(lock.lastModifiedSync());
  }
  final dartTool = p.join(destination, '.dart_tool');
  Directory(dartTool).createSync(recursive: true);
  // Where the member finds its workspace: the copy has none.
  final reference = File(p.join(dartTool, 'pub', 'workspace_ref.json'));
  if (reference.existsSync()) {
    reference.deleteSync();
  }
  // `flutter test` reads it next to the configuration.
  final graph = File(p.join(configDirectory, 'package_graph.json'));
  if (graph.existsSync()) {
    graph.copySync(p.join(dartTool, 'package_graph.json'));
  }
  _ownFile(p.join(dartTool, 'package_config.json')).writeAsStringSync(
    copyPackageConfig(
      config: File(
        p.join(configDirectory, 'package_config.json'),
      ).readAsStringSync(),
      configDirectory: configDirectory,
      root: root,
      movedTo: movedTo,
    ),
  );
}

/// Gives the copy in [destination] of [root], a package that is not a
/// member of a pub workspace, a package configuration of its own
/// ([copyPackageConfig], with [movedTo]), from the one of [root]. Written
/// now, it is newer than the pubspec and the lock file of the copy.
void reresolveCopy(
  String root,
  String destination, {
  required Map<String, String> movedTo,
}) {
  final configDirectory = p.join(root, '.dart_tool');
  final config = _ownFile(
    p.join(destination, '.dart_tool', 'package_config.json'),
  )..parent.createSync(recursive: true);
  config.writeAsStringSync(
    copyPackageConfig(
      config: File(
        p.join(configDirectory, 'package_config.json'),
      ).readAsStringSync(),
      configDirectory: configDirectory,
      root: root,
      movedTo: movedTo,
    ),
  );
}

/// The file at [path] in a copy, where a link that the copy kept is removed
/// first: writing through it would change the file that it leads to, outside
/// the copy.
File _ownFile(String path) {
  final link = Link(path);
  if (link.existsSync()) {
    link.deleteSync();
  }
  return File(path);
}

/// Removes [directory] with everything in it, if it is there.
void removeDirectory(String directory) {
  final found = Directory(directory);
  if (found.existsSync()) {
    found.deleteSync(recursive: true);
  }
}
