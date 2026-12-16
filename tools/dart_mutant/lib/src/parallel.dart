import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:path/path.dart' as p;

import 'json.dart';

/// The most test runs that are started at a time when `--jobs` does not say.
const maxDefaultJobs = 4;

/// How many test runs are started at a time when `--jobs` does not say, on a
/// machine with [processors] logical processors: a quarter of them, at least
/// one and at most [maxDefaultJobs].
///
/// One test run is more than one busy thread (the compiler, the test runner
/// and the process that runs the tests), so the number of processors itself
/// would be too many: the runs then slow each other down, and what a mutant
/// costs comes close to its time limit.
int defaultJobs(int processors) => max(1, min(processors ~/ 4, maxDefaultJobs));

/// The directories that are not copied into a working copy, wherever they
/// are in the package: what version control and the tools write, which no
/// test reads and which can be large.
const skippedDirectories = {
  '.git',
  'node_modules',
  'Pods',
  '.gradle',
  '.idea',
  '.symlinks',
};

/// The same, for a directory at the top of the package only. `build` is the
/// output of `flutter build`; further down (`lib/src/build`) it can be
/// source.
const skippedAtTop = {'build', 'coverage', 'reports'};

/// The directories of the platforms of a Flutter app, at the top of the
/// package. A `build` directory anywhere below one of them is the output of
/// that platform's build tool.
const platformDirectories = {
  'android',
  'ios',
  'linux',
  'macos',
  'web',
  'windows',
};

/// The same, directly below a `.dart_tool` (of the package, or of a package
/// inside it): the state of this tool (the working copies are in it), and
/// the caches of the build tools, and the private install of this tool that
/// `test_gates` keeps (`test_gates`). What the test runners need
/// (`package_config.json`, `version`, the snapshot of the test runner, the
/// native assets) is copied.
const skippedInDartTool = {
  'dart_mutant',
  'build',
  'flutter_build',
  'test_gates',
};

/// True when [path] (relative to the package, with `/`), or a directory above
/// it, is left out of a working copy.
bool skippedInCopy(String path) {
  final segments = path.split('/');
  for (final (index, segment) in segments.indexed) {
    if (skippedDirectories.contains(segment)) {
      return true;
    }
    if (index == 0 && skippedAtTop.contains(segment)) {
      return true;
    }
    // (`build` itself is no platform directory, so this is never the first
    // segment.)
    if (segment == 'build' && platformDirectories.contains(segments.first)) {
      return true;
    }
    if (index > 0 &&
        segments[index - 1] == '.dart_tool' &&
        skippedInDartTool.contains(segment)) {
      return true;
    }
  }
  return false;
}

final _member = RegExp(r'^resolution:\s*workspace', multiLine: true);
final _workspaceRoot = RegExp(r'^workspace:', multiLine: true);

/// True when [pubspec] is the one of the root of a pub workspace.
bool isWorkspaceRoot(String pubspec) =>
    _workspaceRoot.hasMatch(pubspec.replaceAll('\r\n', '\n'));

/// True when [pubspec] makes its package a member of a pub workspace
/// (`resolution: workspace`): its package configuration is the one of the
/// workspace, in a directory above it.
bool isWorkspaceMember(String pubspec) =>
    _member.hasMatch(pubspec.replaceAll('\r\n', '\n'));

/// [pubspec] of a member of a pub workspace, for a working copy of it: a
/// package of its own, which the workspace does not list. Without
/// `resolution: workspace`, `dart test` does not look for the workspace
/// above the copy.
String standalonePubspec(String pubspec) => pubspec.replaceAll(
  RegExp(r'^resolution:\s*workspace[^\r\n]*(\r?\n)?', multiLine: true),
  '',
);

/// The package configuration of a working copy of the package in [root]
/// (absolute; [resolvedRoot] is it without symbolic links, when that is
/// another path), from its package configuration [config], which is in
/// [configDirectory] (absolute).
///
/// A package in [root] is in the copy, at the same place: it is given
/// relative to the `.dart_tool` of the copy. A package in a directory that
/// is a key of [movedTo] (absolute), and not in [root] inside it, is given
/// at the same place in the absolute path it maps to: the copy of the package that is mutated, for
/// the copy of the package that holds its tests. Every other package is
/// given at its absolute path, which is the same from anywhere.
String copyPackageConfig({
  required String config,
  required String configDirectory,
  required String root,
  String? resolvedRoot,
  Map<String, String> movedTo = const {},
}) {
  final decoded = asObject(jsonDecode(config))!;
  final packages = decoded['packages']! as List<Object?>;
  for (final package in packages) {
    final entry = asObject(package);
    final rootUri = entry?['rootUri'];
    if (entry == null || rootUri is! String) {
      continue;
    }
    final uri = Uri.parse(rootUri);
    if (uri.hasScheme && !uri.isScheme('file')) {
      continue;
    }
    final written = p.normalize(
      uri.hasScheme
          ? uri.toFilePath()
          : p.join(configDirectory, p.fromUri(Uri(path: uri.path))),
    );
    // A package named through a link to a package that is moved (`/alias`
    // to the package that is mutated) is moved too.
    bool moved(String location) => movedTo.keys.any(
      (from) => location == from || p.isWithin(from, location),
    );
    final resolved = _resolved(written);
    final location = !moved(written) && moved(resolved) ? resolved : written;
    final inside = [root, ?resolvedRoot].firstWhere(
      (root) => location == root || p.isWithin(root, location),
      orElse: () => '',
    );
    int depth(String from) {
      final relative = p.relative(location, from: from);
      return relative == '.' ? 0 : p.split(relative).length;
    }

    // The closest directory that holds the package: the package with the
    // tests can be inside a package that is moved, or hold one.
    final holders = [
      for (final from in movedTo.keys)
        if (location == from || p.isWithin(from, location)) from,
    ]..sort((a, b) => depth(a) - depth(b));
    final from = holders.firstOrNull ?? '';
    if (from.isNotEmpty && (inside.isEmpty || depth(from) < depth(inside))) {
      final relative = p.relative(location, from: from);
      final moved = movedTo[from]!;
      entry['rootUri'] = p
          .toUri(relative == '.' ? moved : p.join(moved, relative))
          .toString();
      continue;
    }
    final relative = p.relative(location, from: inside);
    entry['rootUri'] = inside.isEmpty
        ? p.toUri(location).toString()
        : relative == '.'
        ? '../'
        : '../${p.toUri(relative)}';
  }
  return const JsonEncoder.withIndent('  ').convert(decoded);
}

/// [path] without symbolic links, or [path] when it is not there.
String _resolved(String path) {
  try {
    return Directory(path).resolveSymbolicLinksSync();
  } on FileSystemException {
    return path;
  }
}

/// Why the package in [root] (absolute) cannot be run from a copy of its
/// directory, or `null` when it can. [resolvedRoot] is [root] without
/// symbolic links, when that is another path: the package configuration can
/// name the package by either.
///
/// [pubspec] is its `pubspec.yaml` and [packageConfig] its
/// `.dart_tool/package_config.json` (`null` when there is none). A copy is a
/// directory somewhere else, so it only works when nothing in the package
/// configuration depends on where the package is:
///
/// - the root of a pub workspace has its members in it;
/// - a `path:` dependency outside the package (`../shared`) is written
///   relative to the package, and would point somewhere else from the copy;
/// - a package inside the package that is written as an absolute path would
///   still be read from the package, not from the copy, so that a mutant in
///   the copy would not be seen by the tests.
///
/// A `path:` dependency inside the package (`packages/api`) is written
/// relative and is copied with the package.
///
/// A member of a pub workspace has no configuration of its own:
/// [packageConfig] is the one of the workspace. Its copies get one of
/// their own ([copyPackageConfig]), where every package is where it is.
String? copyObstacle({
  required String root,
  required String pubspec,
  required String? packageConfig,
  String? resolvedRoot,
}) {
  bool inPackage(String location) => [
    root,
    ?resolvedRoot,
  ].any((root) => location == root || p.isWithin(root, location));

  if (isWorkspaceRoot(pubspec)) {
    return 'the package is the root of a pub workspace';
  }
  final member = isWorkspaceMember(pubspec);
  if (packageConfig == null) {
    return member
        ? 'the package is part of a pub workspace that has no '
              '.dart_tool/package_config.json'
        : 'the package has no .dart_tool/package_config.json of its own';
  }
  final Object? decoded;
  try {
    decoded = jsonDecode(packageConfig);
  } on FormatException {
    return '.dart_tool/package_config.json is not valid JSON';
  }
  final packages = asObject(decoded)?['packages'];
  if (packages is! List) {
    return '.dart_tool/package_config.json lists no packages';
  }
  if (member) {
    return null;
  }
  final configDirectory = p.join(root, '.dart_tool');
  for (final package in packages) {
    final entry = asObject(package);
    final name = entry?['name'];
    final rootUri = entry?['rootUri'];
    if (rootUri is! String) {
      continue;
    }
    final Uri uri;
    try {
      uri = Uri.parse(rootUri);
    } on FormatException {
      continue;
    }
    if (uri.hasScheme) {
      if (!uri.isScheme('file')) {
        continue;
      }
      final location = p.normalize(uri.toFilePath());
      if (inPackage(location)) {
        return 'the package "$name" is inside the package and written as an '
            'absolute path in .dart_tool/package_config.json';
      }
    } else {
      final location = p.normalize(
        p.join(configDirectory, p.fromUri(Uri(path: uri.path))),
      );
      if (!inPackage(location)) {
        return 'the dependency "$name" is at a path relative to the package '
            '($rootUri)';
      }
    }
  }
  return null;
}
