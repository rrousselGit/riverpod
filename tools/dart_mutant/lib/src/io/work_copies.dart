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

/// Makes [destination] stand for the pub workspace in [workspace], with a
/// copy ([copyPackage]) of its package in [root] at the place the package
/// has in the workspace, and returns the path of that copy (all absolute,
/// [workspace] and [root] without symbolic links, [root] inside
/// [workspace]).
///
/// The package configuration of a workspace is in the directory of the
/// workspace and names its packages relative to it, so a copy of one package
/// alone has none. Here the copy finds, above it, what the package finds
/// above itself:
///
/// - `pubspec.yaml` and `pubspec.lock` of the workspace, and the files of
///   its `.dart_tool` (the package configuration among them), copied with
///   their times, as [copyPackage] does and for the same reason;
/// - everything else of the workspace, and of the directories between it
///   and the package, as a symbolic link to the real one: the other
///   packages of the workspace are read from where they are, and only the
///   package in [root] is read from the copy.
///
/// The packages in [also] (absolute, without symbolic links, inside
/// [workspace]) are copied as [root] is, each at its place: the package with
/// the tests of [root], when they are in another package of the workspace.
String copyWorkspacePackage(
  String workspace,
  String root,
  String destination, {
  List<String> also = const [],
}) {
  final copied = {root, ...also};

  void copyFile(File file, String target) {
    file.copySync(target);
    File(target).setLastModifiedSync(file.lastModifiedSync());
  }

  void visit(String from, String to, {required bool top}) {
    Directory(to).createSync(recursive: true);
    for (final entity in Directory(from).listSync(followLinks: false)) {
      final name = p.basename(entity.path);
      final source = p.join(from, name);
      final target = p.join(to, name);
      if (copied.contains(source)) {
        copyPackage(source, target);
      } else if (copied.any((package) => p.isWithin(source, package))) {
        visit(source, target, top: false);
      } else if (skippedDirectories.contains(name) ||
          top && skippedAtTop.contains(name)) {
        continue;
      } else if (top && name == '.dart_tool' && entity is Directory) {
        Directory(target).createSync();
        for (final inside in entity.listSync(followLinks: false)) {
          final name = p.basename(inside.path);
          if (inside is File) {
            copyFile(inside, p.join(target, name));
          } else if (!skippedInDartTool.contains(name)) {
            Link(p.join(target, name)).createSync(inside.path);
          }
        }
      } else if (top && entity is File && name.startsWith('pubspec')) {
        copyFile(entity, target);
      } else {
        Link(target).createSync(entity.path);
      }
    }
  }

  visit(workspace, destination, top: true);
  return p.join(destination, p.relative(root, from: workspace));
}

/// Removes [directory] with everything in it, if it is there.
void removeDirectory(String directory) {
  final found = Directory(directory);
  if (found.existsSync()) {
    found.deleteSync(recursive: true);
  }
}
