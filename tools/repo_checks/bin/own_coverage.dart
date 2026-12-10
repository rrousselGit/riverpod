import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:repo_checks/src/own_coverage.dart';

/// Writes the coverage of a package's lib/ files by their own tests only,
/// for scripts/coverage.sh.
///
/// Usage:
///
/// ```sh
/// dart run repo_checks:own_coverage <name> <lib> <base> <suites> <owners> <out>
/// ```
///
/// - `name` and `lib`: the package whose lib/ folder, at the absolute path
///   `lib`, is reported on. `package:<name>/` URIs resolve to it.
/// - `base`: the folder that relative paths of lcov reports are relative to,
///   the package whose tests ran.
/// - `suites`: one `<test>\t<coverage>` line per test file, where `coverage`
///   is what that test file collected alone: a `.vm.json` of
///   `dart test --coverage`, or an lcov report.
/// - `owners`: one `<test>\t<file>` line per lib/ file and test of it.
/// - `out`: the lcov report to write.
///
/// Every path is absolute. See [ownCoverage].
void main(List<String> args) {
  if (args case [
    final name,
    final lib,
    final base,
    final suitesPath,
    final ownersPath,
    final out,
  ]) {
    final packages = {name: p.normalize(lib)};
    final suites = <String, Coverage>{};
    for (final [test, coverage] in _rows(suitesPath)) {
      final content = File(coverage).readAsStringSync();
      final parsed = coverage.endsWith('.json')
          ? parseVmCoverage(content, packages)
          : parseLcov(content, base);
      // A test file is listed once, but be safe and merge.
      final merged = suites.putIfAbsent(p.normalize(test), () => {});
      for (final MapEntry(key: path, value: lines) in parsed.entries) {
        final into = merged.putIfAbsent(path, () => {});
        for (final MapEntry(key: line, value: hits) in lines.entries) {
          into[line] = (into[line] ?? 0) + hits;
        }
      }
    }
    final owners = <String, Set<String>>{};
    for (final [test, file] in _rows(ownersPath)) {
      owners.putIfAbsent(p.normalize(test), () => {}).add(p.normalize(file));
    }
    final coverage = ownCoverage(
      suites: suites,
      owners: owners,
      include: (path) => p.isWithin(packages[name]!, path),
    );
    File(out)
      ..parent.createSync(recursive: true)
      ..writeAsStringSync(formatLcov(coverage));
    return;
  }
  stderr.writeln(
    'Usage: dart run repo_checks:own_coverage '
    '<name> <lib> <base> <suites> <owners> <out>',
  );
  exitCode = 2;
}

Iterable<List<String>> _rows(String path) => File(path)
    .readAsLinesSync()
    .where((line) => line.isNotEmpty)
    .map((line) => line.split('\t'));
