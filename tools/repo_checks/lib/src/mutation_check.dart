import 'dart:convert';
import 'dart:math';

import 'package:meta/meta.dart';
import 'package:path/path.dart' as p;
import 'package:yaml/yaml.dart';

import 'mutation_scope.dart';

/// The path of the baseline file, relative to the repository root.
@internal
const mutationBaselinePath = 'baselines/mutation.yaml';

/// Parses the content of [mutationBaselinePath]: for each file, relative to
/// the repository root, the patches of the mutants of it that its own test
/// lets survive, as the `patch` of [Survivor].
///
/// Throws a [FormatException] if it is malformed.
@internal
Map<String, List<String>> parseMutationBaseline(String content) {
  final yaml = loadYaml(content, sourceUrl: Uri.parse(mutationBaselinePath));
  if (yaml is! YamlMap) {
    throw const FormatException('$mutationBaselinePath must be a map');
  }

  final unknownKeys = yaml.keys.toSet().difference({'baseline'});
  if (unknownKeys.isNotEmpty) {
    throw FormatException('Unknown keys: ${unknownKeys.join(', ')}');
  }

  final baseline = yaml['baseline'] ?? YamlMap();
  if (baseline is! YamlMap ||
      baseline.entries.any(
        (e) =>
            e.key is! String ||
            e.value is! YamlList ||
            (e.value as YamlList).isEmpty ||
            (e.value as YamlList).any((patch) => patch is! String),
      )) {
    throw const FormatException(
      '`baseline` must map paths to non-empty lists of patches',
    );
  }
  return {
    for (final MapEntry(:key, :value) in baseline.entries)
      key as String: (value as YamlList).cast<String>().toList(),
  };
}

/// Returns [content], the content of [mutationBaselinePath], with the
/// entries of the files of [patches] set to their patches, or removed for
/// none. The comments above `baseline:` are kept.
@internal
String updateMutationBaseline(
  String content,
  Map<String, List<String>> patches,
) {
  final entries = {...parseMutationBaseline(content), ...patches}
    ..removeWhere((_, patches) => patches.isEmpty);
  final lines = const LineSplitter().convert(content);
  final header = lines.takeWhile((line) => !line.startsWith('baseline:'));

  final buffer = StringBuffer()..writeAll(header.map((line) => '$line\n'));
  if (entries.isEmpty) return (buffer..writeln('baseline: {}')).toString();
  buffer.writeln('baseline:');
  for (final path in entries.keys.toList()..sort()) {
    buffer.writeln('  $path:');
    for (final patch in entries[path]!) {
      buffer.writeln('    - |-');
      for (final line in const LineSplitter().convert(patch)) {
        buffer.writeln('      $line');
      }
    }
  }
  return buffer.toString();
}

/// The lines [first] to [last] of [source], counted from 1, as a patch that
/// replaces the text from [start] to [end], offsets in [source], with
/// [replacement]: the lines before the mutant, each after `- `, then the
/// lines after it, each after `+ `, without their common indentation nor
/// their trailing spaces.
String _patch(
  String source, {
  required List<int> lineStarts,
  required int first,
  required int last,
  required int start,
  required int end,
  required String replacement,
}) {
  final from = lineStarts[first - 1];
  final to = last < lineStarts.length ? lineStarts[last] - 1 : source.length;
  final before = const LineSplitter().convert(source.substring(from, to));
  final after = const LineSplitter().convert(
    source.substring(from, start) + replacement + source.substring(end, to),
  );
  final lines = [
    for (final line in [...before, ...after]) line.trimRight(),
  ];
  final indent = lines
      .where((line) => line.isNotEmpty)
      .map((line) => line.length - line.trimLeft().length)
      .fold<int?>(null, (a, b) => a == null || b < a ? b : a);
  String strip(String line) =>
      line.trimRight().isEmpty ? '' : line.trimRight().substring(indent ?? 0);
  String mark(String sign, String line) =>
      strip(line).isEmpty ? sign : '$sign ${strip(line)}';
  return [
    for (final line in before) mark('-', line),
    for (final line in after) mark('+', line),
  ].join('\n');
}

/// What two patches of the same mutant have in common, so that it is found
/// in the baseline even after its lines were indented, wrapped or joined
/// differently: the text that the patch removes, then the text that it adds,
/// without whitespace.
@internal
String patchKey(String patch) {
  final removed = StringBuffer();
  final added = StringBuffer();
  for (final line in const LineSplitter().convert(patch)) {
    if (line.startsWith('-')) {
      removed.writeln(line.substring(1));
    } else if (line.startsWith('+')) {
      added.writeln(line.substring(1));
    }
  }
  String collapse(StringBuffer text) =>
      text.toString().replaceAll(RegExp(r'\s'), '');
  return '${collapse(removed)}\n${collapse(added)}';
}

/// A mutant that no test of its file killed, from `line` and `column` to
/// `lastLine`. `patch` shows the lines it changes, before and after (see
/// [_patch]), which is how [mutationBaselinePath] lists it.
@internal
typedef Survivor = ({
  int line,
  int column,
  int lastLine,
  String mutator,
  String original,
  String replacement,
  String patch,
});

/// The surviving mutants of each file of a dart_mutant [report], in the
/// mutation-testing-elements JSON schema, by path relative to the repository
/// root. [package] is the path of the mutated package, relative to the
/// repository root, which the paths of the report are relative to.
///
/// Files without survivors are included, with an empty list.
///
/// Throws a [FormatException] if [report] does not follow the schema.
@internal
Map<String, List<Survivor>> parseMutationReport(
  String report, {
  required String package,
}) {
  final json = jsonDecode(report);
  final files = json is Map ? json['files'] : null;
  if (files is! Map) {
    throw const FormatException('The report has no `files`');
  }

  return {
    for (final MapEntry(:key, :value) in files.entries)
      p.posix.join(package, key as String): _survivors(key, value),
  };
}

List<Survivor> _survivors(String path, Object? file) {
  if (file is! Map || file['source'] is! String || file['mutants'] is! List) {
    throw FormatException('`$path` has no `source` or `mutants`');
  }
  final source = file['source'] as String;
  final lineStarts = [0, for (final m in '\n'.allMatches(source)) m.end];
  int offset(Object? position) {
    if (position case {'line': final int line, 'column': final int column}) {
      return lineStarts[line - 1] + column - 1;
    }
    throw FormatException('`$path` has a mutant with a malformed location');
  }

  Survivor survivor({
    required int line,
    required int column,
    required Object? start,
    required Object? end,
    required String mutator,
    required String replacement,
  }) {
    final from = offset(start);
    final to = offset(end);
    final lastLine = linesOf(source, from, to).last;
    return (
      line: line,
      column: column,
      lastLine: lastLine,
      mutator: mutator,
      original: source.substring(from, to),
      replacement: replacement,
      patch: _patch(
        source,
        lineStarts: lineStarts,
        first: line,
        // The end is exclusive: a mutant that ends at the start of a line
        // still needs that line, whose text follows its replacement.
        last: max(
          lastLine,
          '\n'.allMatches(source.substring(0, to)).length + 1,
        ),
        start: from,
        end: to,
        replacement: replacement,
      ),
    );
  }

  return [
    for (final mutant in file['mutants'] as List)
      if (mutant case {
        'status': 'Survived',
        'mutatorName': final String mutator,
        'replacement': final String replacement,
        'location': {
          'start':
              {'line': final int line, 'column': final int column} &&
              final start,
          'end': final end,
        },
      })
        survivor(
          line: line,
          column: column,
          start: start,
          end: end,
          mutator: mutator,
          replacement: replacement,
        ),
  ];
}

/// For each file of an [lcov] report, by path relative to the package at
/// [packageRoot], the lines it lists, and whether one of its runs hit them.
///
/// The paths of the report are either relative to the package or absolute.
@internal
Map<String, Map<int, bool>> parseLcovLines(
  String lcov, {
  required String packageRoot,
}) {
  final result = <String, Map<int, bool>>{};
  Map<int, bool>? lines;
  for (final line in const LineSplitter().convert(lcov)) {
    if (line.startsWith('SF:')) {
      var path = line.substring(3);
      if (p.isAbsolute(path)) path = p.relative(path, from: packageRoot);
      lines = result.putIfAbsent(p.split(path).join('/'), () => {});
    } else if (line.startsWith('DA:') && lines != null) {
      final [number, hits, ...] = line.substring(3).split(',');
      final n = int.parse(number);
      // A file may be listed once per isolate.
      lines[n] = (lines[n] ?? false) || int.parse(hits) > 0;
    }
  }
  return result;
}

/// Checks that the surviving mutants of each file of [survivors] are those
/// that [baseline] lists for it (none if unlisted), matched by [patchKey],
/// and that every file of [baseline] exists.
///
/// [neverRun] tells whether the test of a file never runs a line of it,
/// which explains why a mutant there survived.
///
/// With [changed], the lines a change touches of each file, by path relative
/// to the repository root, only the mutants on those lines were run: then
/// none of them may survive, and [baseline] is not compared, as it lists
/// the survivors of whole files.
///
/// Returns the problems found, one per line.
@internal
List<String> checkMutations({
  required Map<String, List<String>> baseline,
  required Map<String, List<Survivor>> survivors,
  required bool Function(String path, int line) neverRun,
  required bool Function(String path) exists,
  Map<String, Set<int>>? changed,
}) {
  final problems = <String>[];
  void list(String path, List<Survivor> found) {
    for (final s in found) {
      final why = neverRun(path, s.line)
          ? 'its test never runs this line'
          : 'its test does not check this';
      problems.add(
        '  $path:${s.line}:${s.column} ${s.mutator}: '
        '`${_snippet(s.original)}` → `${_snippet(s.replacement)}` ($why)',
      );
    }
  }

  for (final path in survivors.keys.toList()..sort()) {
    if (changed != null) {
      final lines = changed[path] ?? const {};
      final found = [
        for (final s in survivors[path]!)
          if (touches((first: s.line, last: s.lastLine), lines)) s,
      ];
      if (found.isNotEmpty) {
        problems.add(
          '$path: ${found.length} surviving mutants on the lines this change '
          'touches:',
        );
        list(path, found);
      }
      continue;
    }

    // The patches of the baseline that no survivor matched yet, by key.
    final listed = <String, List<String>>{};
    for (final patch in baseline[path] ?? const <String>[]) {
      listed.putIfAbsent(patchKey(patch), () => []).add(patch);
    }
    final unlisted = <Survivor>[];
    for (final s in survivors[path]!) {
      final matches = listed[patchKey(s.patch)];
      if (matches == null || matches.isEmpty) {
        unlisted.add(s);
      } else {
        matches.removeAt(0);
      }
    }
    final killed = [for (final patches in listed.values) ...patches];

    if (unlisted.isNotEmpty) {
      problems.add(
        '$path: ${unlisted.length} surviving mutants that '
        '$mutationBaselinePath does not list:',
      );
      list(path, unlisted);
    }
    if (killed.isNotEmpty) {
      problems.add(
        '$path: ${killed.length} mutants that $mutationBaselinePath lists no '
        'longer survive: remove them from it',
      );
      for (final patch in killed) {
        problems.addAll(
          const LineSplitter().convert(patch).map((line) => '    $line'),
        );
      }
    }
  }
  for (final path in baseline.keys.toList()..sort()) {
    if (!exists(path)) {
      problems.add('$path: listed by $mutationBaselinePath, but not found');
    }
  }
  return problems;
}

/// [code] on one line, shortened, as a mutant may span a whole block.
String _snippet(String code) {
  final line = code.replaceAll(RegExp(r'\s+'), ' ');
  return line.length <= 60 ? line : '${line.substring(0, 57)}...';
}
