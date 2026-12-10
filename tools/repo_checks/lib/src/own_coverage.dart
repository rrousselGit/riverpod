import 'dart:convert';

import 'package:path/path.dart' as p;

/// The hits of each line of each file: file path -> line -> hits.
typedef Coverage = Map<String, Map<int, int>>;

/// Parses the coverage that `dart test --coverage=<dir>` writes for one test
/// file, a `<test>.vm.json`.
///
/// Sources are resolved to absolute paths: `file:` URIs as they are, and
/// `package:<name>/...` URIs through [packages], the lib/ folder of each
/// package by name. Sources of other packages, or of the SDK, are left out.
Coverage parseVmCoverage(String json, Map<String, String> packages) {
  final decoded = jsonDecode(json) as Map<String, Object?>;
  final result = <String, Map<int, int>>{};
  // A test file whose tests all skip writes `{}`.
  if (decoded.isEmpty) return result;
  final entries = switch (decoded['coverage']) {
    final List<Object?> entries => entries,
    _ => throw FormatException('No coverage in $json'),
  };
  for (final entry in entries) {
    if (entry case {
      'source': final String source,
      'hits': final List<Object?> hits,
    }) {
      final path = _resolve(source, packages);
      if (path != null) _addHits(result.putIfAbsent(path, () => {}), hits);
    } else {
      throw FormatException('Unexpected coverage entry $entry');
    }
  }
  return result;
}

/// Adds [hits], alternating lines and their hits, to [lines].
void _addHits(Map<int, int> lines, List<Object?> hits) {
  for (var k = 0; k + 1 < hits.length; k += 2) {
    final count = hits[k + 1]! as int;
    // A line, or a range of lines with the same hits, as "first-last".
    final (first, last) = switch (hits[k]) {
      final int line => (line, line),
      final String range => (
        int.parse(range.split('-').first),
        int.parse(range.split('-').last),
      ),
      final other => throw FormatException('Unexpected hit $other'),
    };
    for (var line = first; line <= last; line++) {
      lines[line] = (lines[line] ?? 0) + count;
    }
  }
}

String? _resolve(String source, Map<String, String> packages) {
  final uri = Uri.parse(source);
  switch (uri.scheme) {
    case 'file':
      return p.normalize(uri.toFilePath());
    case 'package':
      final [name, ...rest] = uri.pathSegments;
      final lib = packages[name];
      if (lib == null) return null;
      return p.normalize(p.joinAll([lib, ...rest]));
  }
  return null;
}

/// Parses an lcov report, such as the one `flutter test --coverage` writes,
/// with the relative paths of its files resolved against [base].
Coverage parseLcov(String lcov, String base) {
  final result = <String, Map<int, int>>{};
  Map<int, int>? lines;
  for (final line in const LineSplitter().convert(lcov)) {
    if (line.startsWith('SF:')) {
      final path = p.normalize(p.join(base, line.substring(3)));
      lines = result.putIfAbsent(path, () => {});
    } else if (line.startsWith('DA:') && lines != null) {
      final [number, hits, ...] = line.substring(3).split(',');
      final key = int.parse(number);
      lines[key] = (lines[key] ?? 0) + int.parse(hits);
    } else if (line == 'end_of_record') {
      lines = null;
    }
  }
  return result;
}

/// The coverage of each file by its own tests only.
///
/// [suites] holds the coverage that each test file (by path) collected on
/// its own, and [owners] the files that each test file tests. Every line that
/// any test file reports is kept, so that a file stays in the report, but its
/// hits only count when they come from a test of the file. A line only
/// other tests run is then reported as not covered.
///
/// Only the files that [include] accepts are kept.
Coverage ownCoverage({
  required Map<String, Coverage> suites,
  required Map<String, Set<String>> owners,
  required bool Function(String path) include,
}) {
  final result = <String, Map<int, int>>{};
  for (final MapEntry(key: suite, value: coverage) in suites.entries) {
    final owned = owners[suite] ?? const {};
    for (final MapEntry(key: path, value: lines) in coverage.entries) {
      if (!include(path)) continue;
      final merged = result.putIfAbsent(path, () => {});
      final counts = owned.contains(path);
      for (final MapEntry(key: line, value: hits) in lines.entries) {
        merged[line] = (merged[line] ?? 0) + (counts ? hits : 0);
      }
    }
  }
  return result;
}

/// Formats [coverage] as an lcov report, files and lines sorted.
String formatLcov(Coverage coverage) {
  final buffer = StringBuffer();
  for (final path in coverage.keys.toList()..sort()) {
    final lines = coverage[path]!;
    buffer.writeln('SF:$path');
    final numbers = lines.keys.toList()..sort();
    for (final line in numbers) {
      buffer.writeln('DA:$line,${lines[line]}');
    }
    buffer.writeln('LF:${numbers.length}');
    buffer.writeln('LH:${numbers.where((line) => lines[line]! > 0).length}');
    buffer.writeln('end_of_record');
  }
  return buffer.toString();
}
