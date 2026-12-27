import 'dart:async';
import 'dart:io';

import 'package:analysis_server_plugin/edit/dart/correction_producer.dart';
import 'package:analysis_server_plugin/registry.dart';
import 'package:analysis_server_plugin/src/correction/fix_generators.dart';
import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/dart/analysis/results.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/diagnostic/diagnostic.dart';
import 'package:analyzer/error/listener.dart';
import 'package:analyzer/source/line_info.dart';
import 'package:analyzer/src/dart/analysis/analysis_context_collection.dart';
import 'package:analyzer/src/dart/analysis/file_byte_store.dart';
import 'package:analyzer/src/dart/ast/ast.dart';
import 'package:analyzer/src/ignore_comments/ignore_info.dart';
import 'package:analyzer/src/lint/config.dart';
import 'package:analyzer_plugin/protocol/protocol_common.dart';
import 'package:analyzer_plugin/utilities/change_builder/change_builder_core.dart';
import 'package:collection/collection.dart';
import 'package:dart_style/dart_style.dart';
import 'package:glob/glob.dart';
import 'package:path/path.dart' as p;
import 'package:riverpod_lint/main.dart';
import 'package:riverpod_analyzer_utils/riverpod_analyzer_utils.dart';
import 'package:test/test.dart';
import 'package:yaml/yaml.dart';

import 'encoders.dart';
import 'io_utils.dart';
import 'registry.dart';
import 'context.dart';
import 'string.dart';

Future<void> main() async {
  final registry = _PluginRegistry();
  plugin.register(registry);

  final filesToAnalyze = await _findFilesToAnalyze().toList();
  final codegenExcludes = _readCodegenExcludes();

  // What the analyzer computes of the fixtures and of what they import (the
  // whole of Flutter) is kept for the next run, as the analysis server does.
  // It is most of the time of a run that only tests a few fixtures, as those
  // of scripts/mutation.sh do.
  final cache = Directory(p.join('.dart_tool', 'plugin_test_analysis'))
    ..createSync(recursive: true);
  final byteStore = FileByteStore(cache.absolute.path);
  // It writes in the background: without this, a run may end before it is
  // done.
  tearDownAll(byteStore.flush);

  final collection = AnalysisContextCollectionImpl(
    includedPaths: filesToAnalyze.map((e) => e.absolute.path).toList(),
    sdkPath: dartSdkPath,
    byteStore: byteStore,
  );

  for (final file in filesToAnalyze) {
    final relativePath = p.posix.joinAll(
      p.split(p.relative(file.absolute.path)),
    );
    // Named after the path rather than the name of the file, which other
    // folders may use too: `--name` can then pick the fixtures of one lint
    // or assist, by their folder.
    group(relativePath, () {
      late final ResolvedUnitResult unit;
      late final ResolvedLibraryResult library;
      late final Set<String> testIds;

      setUpAll(() async {
        final context = collection.contextFor(file.absolute.path);
        final session = context.currentSession;

        final unitResult = await session.getResolvedUnit(file.absolute.path);
        unitResult as ResolvedUnitResult;
        unit = unitResult;

        final libraryResult = await session.getResolvedLibrary(
          file.absolute.path,
        );
        libraryResult as ResolvedLibraryResult;

        library = libraryResult;

        testIds = _findTestIds(unit);
        _verifyAllIdsExist(registry, testIds);
      });

      // First, as the analyzer runs the rules on files that nothing parsed yet.
      test('diagnostics', () {
        _expectDiagnosticsMatchIgnores(registry, unit: unit, library: library);
      });

      _testProducers(
        registry.assists,
        () => (
          unit: unit,
          library: library,
          selections: [
            // Every cursor position, so that the goldens show the whole range
            // where the assist is offered.
            for (var offset = 0; offset <= unit.content.length; offset++)
              (offset: offset, length: 0, diagnostic: null),
          ],
          testIds: testIds,
        ),
        file,
        groupName: 'assist',
        id: (producer) => producer.assistKind!.id,
      );

      _testFixes(
        registry,
        () => (
          unit: unit,
          library: library,
          testIds: testIds,
        ),
        file,
        id: (producer) => producer.fixKind!.id,
      );

      if (codegenExcludes.any((glob) => glob.matches(relativePath))) {
        test('excluded from codegen, so only contains failing cases', () {
          _verifyOnlyFailingProviders(
            registry,
            unit: unit,
            library: library,
            testIds: testIds,
          );
        });
      }
    });
  }
}

/// The `generate_for.exclude` globs of riverpod_generator in `build.yaml`.
List<Glob> _readCodegenExcludes() {
  final buildYaml = loadYaml(File('build.yaml').readAsStringSync()) as YamlMap;
  final excludes =
      buildYaml['targets'][r'$default']['builders']['riverpod_generator']['generate_for']['exclude']
          as YamlList;

  return excludes.cast<String>().map((e) => Glob(e, context: p.posix)).toList();
}

/// Fixtures excluded from codegen must only contain providers that the
/// fixture's rules report. Valid providers belong in a generated fixture,
/// so that riverpod_generator checks they are indeed valid.
void _verifyOnlyFailingProviders(
  _PluginRegistry registry, {
  required ResolvedUnitResult unit,
  required ResolvedLibraryResult library,
  required Set<String> testIds,
}) {
  final rules = registry.rules
      .map((e) => e.$1)
      .where((rule) => testIds.contains(rule.name))
      .toList();
  if (rules.isEmpty) {
    fail(
      'This fixture is excluded from codegen, '
      'but its @TestFor does not name any rule.',
    );
  }

  final diagnostics = _runRules(unit: unit, library: library, rules: rules);

  final validProviders = unit.unit.declarations
      .where(
        (declaration) => switch (declaration) {
          ClassDeclaration() || FunctionDeclaration() => true,
          _ => false,
        },
      )
      .where(
        (declaration) => declaration.metadata.any((annotation) {
          final type = annotation.elementAnnotation
              ?.computeConstantValue()
              ?.type;
          return type != null && riverpodType.isExactlyType(type);
        }),
      )
      .where(
        (declaration) => !diagnostics.any(
          (diagnostic) =>
              diagnostic.offset >= declaration.offset &&
              diagnostic.offset < declaration.end,
        ),
      )
      .map((declaration) => declaration.declaredFragment!.element.displayName)
      .toList();

  if (validProviders.isNotEmpty) {
    fail(
      'This fixture is excluded from codegen (see build.yaml), '
      'so it should only contain failing cases. '
      'No ${rules.map((e) => e.name).join('/')} diagnostic was reported for: '
      '${validProviders.join(', ')}.\n'
      'Move them to a fixture that riverpod_generator runs on.',
    );
  }
}

/// What `flutter analyze` checks on the fixtures (with unnecessary_ignore),
/// as a test: the rules report exactly what `// ignore: riverpod_lint/<code>`
/// comments expect.
void _expectDiagnosticsMatchIgnores(
  _PluginRegistry registry, {
  required ResolvedUnitResult unit,
  required ResolvedLibraryResult library,
}) {
  bool isOurs(IgnoredElement e) =>
      e is IgnoredDiagnosticName && e.pluginName == 'riverpod_lint';

  final ignores = IgnoreInfo.forDart(unit.unit, unit.content);
  final ignoredForFile = ignores.ignoredForFile
      .where(isOurs)
      .map((e) => (e as IgnoredDiagnosticName).name)
      .toSet();

  final expected = {
    for (final MapEntry(key: line, value: elements)
        in ignores.ignoredOnLine.entries)
      for (final element in elements.where(isOurs))
        'line $line: ${(element as IgnoredDiagnosticName).name}',
  };

  final diagnostics = _runRules(
    unit: unit,
    library: library,
    rules: registry.rules.map((e) => e.$1),
    parentsFirst: true,
  );

  // What the user reads: a message, and a correction when the rule has one,
  // with every placeholder filled.
  final placeholder = RegExp(r'\{\d+\}');
  for (final diagnostic in diagnostics) {
    final name = diagnostic.diagnosticCode.lowerCaseName;
    expect(diagnostic.message, isNotEmpty, reason: 'The message of $name');
    expect(
      diagnostic.message,
      isNot(contains(placeholder)),
      reason: 'The message of $name',
    );
    expect(
      diagnostic.correctionMessage,
      anyOf(isNull, allOf(isNotEmpty, isNot(contains(placeholder)))),
      reason: 'The correction of $name',
    );
    // What the IDE shows next to it, such as where a missing dependency is
    // used.
    for (final context in diagnostic.contextMessages) {
      expect(
        context.messageText(includeUrl: true),
        allOf(isNotEmpty, isNot(contains(placeholder))),
        reason: 'A context message of $name',
      );
      expect(
        context.url,
        anyOf(isNull, predicate<String>((url) => Uri.parse(url).isAbsolute)),
        reason: 'The url of a context message of $name',
      );
    }
  }

  final actual = {
    for (final diagnostic in diagnostics)
      if (!ignoredForFile.contains(diagnostic.diagnosticCode.lowerCaseName))
        'line ${unit.lineInfo.getLocation(diagnostic.offset).lineNumber}: '
            '${diagnostic.diagnosticCode.lowerCaseName}',
  };

  expect(
    actual,
    expected,
    reason:
        'The diagnostics (actual) must be those that '
        '"// ignore: riverpod_lint/<code>" comments expect.',
  );
}

void _testFixes(
  _PluginRegistry pluginRegistry,
  ({
    ResolvedLibraryResult library,
    Set<String> testIds,
    ResolvedUnitResult unit,
  })
  Function()
  result,
  File file, {
  required Function(CorrectionProducer<ParsedUnitResult> producer) id,
}) {
  for (final fix in pluginRegistry.fixes) {
    final producerId = id(
      fix.generator(context: StubCorrectionProducerContext.instance),
    );
    _testProducers(
      [fix.generator],
      () {
        final (:unit, :library, :testIds) = result();

        // Fixtures only request a subset of fixes. Avoid traversing the AST
        // for rules whose fixes will be skipped by _testProducers.
        if (!testIds.contains(producerId)) {
          return (
            unit: unit,
            library: library,
            selections: const <_Selection>[],
            testIds: testIds,
          );
        }

        final rules = pluginRegistry.rules
            .where(
              (e) => e.$1.diagnosticCodes.contains(fix.code),
            )
            .single;

        final diagnostics = _runRules(
          unit: unit,
          library: library,
          rules: [rules.$1],
        );

        // As the IDE does, a fix gets the range of the diagnostic it fixes,
        // and the diagnostic itself, rather than the cursor.
        return (
          unit: unit,
          library: library,
          selections: [
            for (final diagnostic in diagnostics)
              if (diagnostic.diagnosticCode == fix.code)
                (
                  offset: diagnostic.offset,
                  length: diagnostic.length,
                  diagnostic: diagnostic,
                ),
          ],
          testIds: testIds,
        );
      },
      file,
      groupName: 'fix',
      id: (producer) => producer.fixKind!.id,
    );
  }
}

void _verifyAllIdsExist(_PluginRegistry plugin, Set<String> testIds) {
  final actualIds = plugin.allIds().toSet();

  expect(
    actualIds,
    containsAll(testIds),
    reason:
        '''
class TestFor {
  const TestFor(this.id);
  ${actualIds.map((e) => "static const $e = TestFor('$e');").join('\n')}

  final String id;
}
''',
  );
}

List<Diagnostic> _runRules({
  required ResolvedUnitResult unit,
  required ResolvedLibraryResult library,
  required Iterable<AbstractAnalysisRule> rules,
  bool parentsFirst = false,
}) {
  final _errorReporter = errorReporter;
  errorReporter = (_) {};

  try {
    final diagnosticsListener = RecordingDiagnosticListener();

    final registry = Registry();
    final context = Context.fromResolvedUnitResult(
      unit,
      library,
      diagnosticsListener,
    );

    for (final rule in rules) {
      rule.reporter = DiagnosticReporter(
        diagnosticsListener,
        unit.libraryFragment.source,
      );

      rule.registerNodeProcessors(registry, context);
    }

    unit.unit.accept(_InvokeVisitor(registry, parentsFirst: parentsFirst));

    return diagnosticsListener.diagnostics;
  } finally {
    errorReporter = _errorReporter;
  }
}

class _InvokeVisitor extends GeneralizingAstVisitor<void> {
  final Registry registry;

  /// Whether the rules see a node before its children, as in the analyzer.
  final bool parentsFirst;

  _InvokeVisitor(this.registry, {this.parentsFirst = false});

  @override
  void visitNode(AstNode node) {
    if (!parentsFirst) super.visitNode(node);

    for (final (_, visitor) in registry.visitors) {
      node.accept(visitor);
    }

    if (parentsFirst) super.visitNode(node);
  }
}

/// Where a producer is run: the cursor for an assist, and the range of the
/// diagnostic for a fix.
typedef _Selection = ({int offset, int length, Diagnostic? diagnostic});

void _testProducers(
  Iterable<ProducerGenerator> producerFactories,
  ({
    ResolvedUnitResult unit,
    ResolvedLibraryResult library,
    Iterable<_Selection> selections,
    Set<String> testIds,
  })
  Function()
  results,
  File file, {
  required String groupName,
  required String Function(CorrectionProducer<ParsedUnitResult> producer) id,
}) {
  for (final producerFactory in producerFactories) {
    final stubProducer = producerFactory(
      context: StubCorrectionProducerContext.instance,
    );
    final producerId = id(stubProducer);

    test('$groupName $producerId', () async {
      final (:unit, :library, :selections, :testIds) = results();
      if (!testIds.contains(producerId)) return;

      // The goldens apply the producer at one location at a time. One that
      // the IDE can also apply in bulk would need tests of that.
      expect(
        stubProducer.canBeAppliedAcrossSingleFile,
        isFalse,
        reason: '$producerId is only tested at a single location',
      );
      expect(
        stubProducer.canBeAppliedAcrossFiles,
        isFalse,
        reason: '$producerId is only tested at a single location',
      );

      final uniqueSourceOutputs =
          <({String header, String editedSource}), List<_Range>>{};
      final _errorReporter = errorReporter;
      errorReporter = (_) {};
      addTearDown(() => errorReporter = _errorReporter);

      for (final selection in selections) {
        final changeBuilder = ChangeBuilder(session: unit.session);
        final context = CorrectionProducerContext.createResolved(
          libraryResult: library,
          unitResult: unit,
          selectionOffset: selection.offset,
          selectionLength: selection.length,
          diagnostic: selection.diagnostic,
        );
        final producer = producerFactory(context: context);
        await producer.compute(changeBuilder);

        // Read once: each read of sourceChange adds the imports again.
        final sourceChange = changeBuilder.sourceChange;
        if (sourceChange.edits.isEmpty) continue;

        final edit = sourceChange.edits.single;

        final editedSource = SourceEdit.applySequence(
          unit.content,
          edit.edits,
        );
        final editedLineInfo = LineInfo.fromContent(editedSource);

        final header = encodePrioritizedSourceChanges(
          unmodifiedSource: unit.content,
          editedSource: editedSource,
          unmodifiedLineInfo: unit.lineInfo,
          editedLineInfo: editedLineInfo,
        );

        final offsetsForEdit =
            uniqueSourceOutputs[(
                  header: header,
                  editedSource: editedSource,
                )] ??=
                [];
        final last = offsetsForEdit.lastOrNull;
        if (selection.diagnostic == null &&
            last != null &&
            last.offset + last.length + 1 == selection.offset) {
          // A cursor right after the end of the previous range extends it.
          offsetsForEdit.last = (offset: last.offset, length: last.length + 1);
        } else {
          offsetsForEdit.add((
            offset: selection.offset,
            length: selection.length,
          ));
        }
      }

      await _expectGoldensMatchProducers(
        uniqueSourceOutputs,
        file,
        producerId: producerId,
        groupName: groupName,
      );
    });
  }
}

extension on File {
  File goldenFile({
    required String id,
    required String groupName,
    required String lineLabel,
  }) {
    final baseName = p.basenameWithoutExtension(path);

    return parent.file(
      '$baseName.$id-$lineLabel.$groupName.dart',
    );
  }

  String get _goldensPattern => '${p.basenameWithoutExtension(path)}.';

  Iterable<File> goldensForFile({
    required String id,
  }) {
    return parent
        .listSync()
        .whereType<File>()
        .where(
          (e) =>
              !e.path.endsWith('.g.dart') && !e.path.endsWith('.freezed.dart'),
        )
        .where(
          (e) {
            final fileName = p.basenameWithoutExtension(e.path);

            if (!fileName.startsWith(_goldensPattern) || e == this)
              return false;

            final [_, idAndIndex, _] = fileName.split('.');
            final [fileId, _] = idAndIndex.split('-');

            return fileId == id;
          },
        );
  }
}

Set<String> _findTestIds(ResolvedUnitResult unit) {
  final library = unit.unit.directives
      .whereType<LibraryDirective>()
      .firstOrNull;
  final testIds = <String>{};

  for (final meta in library?.metadata ?? <Annotation>[]) {
    final annotation = meta.elementAnnotation?.computeConstantValue();
    if (annotation == null) continue;

    if (annotation.type?.element?.name != 'TestFor') continue;

    final id = annotation.getField('id')!.toStringValue();
    if (id == null) continue;

    testIds.add(id);
  }

  if (testIds.isEmpty) {
    throw StateError('No test ids found in ${unit.libraryElement.uri}');
  }

  return testIds;
}

final _goldenWrite = bool.parse(Platform.environment['goldens'] ?? 'false');

Future<void> _expectGoldensMatchProducers(
  Map<({String header, String editedSource}), List<_Range>> uniqueSourceOutputs,
  File file, {
  required String producerId,
  required String groupName,
}) async {
  if (_goldenWrite) {
    await _writeProducerResultToFile(
      uniqueSourceOutputs,
      sourceFile: file,
      producerId: producerId,
      groupName: groupName,
    );
    return;
  }

  await _verifyGoldensMatchProducers(
    uniqueSourceOutputs,
    file,
    producerId: producerId,
    groupName: groupName,
  );
}

Future<void> _verifyGoldensMatchProducers(
  Map<({String header, String editedSource}), List<_Range>> uniqueSourceOutputs,
  File file, {
  required String producerId,
  required String groupName,
}) async {
  final goldens = file
      .goldensForFile(id: producerId)
      .map((e) => e.path)
      .toSet();
  final mismatch = <({String? expected, String actual})>[];
  final missing = <({String filePath})>[];
  final sourceContent = file.readAsStringSync();

  final actualFiles = uniqueSourceOutputs.entries.map(
    (entry) {
      final lineLabel = _goldenLineLabel(
        sourceContent: sourceContent,
        offsets: entry.value.map((e) => e.offset),
      );
      final goldenFile = file.goldenFile(
        id: producerId,
        groupName: groupName,
        lineLabel: lineLabel,
      );

      return (
        goldenFile,
        _encodeProducerOutput(
          sourceFile: file,
          source: entry.key,
          goldenFile: goldenFile,
          producerId: producerId,
          ranges: entry.value,
        ),
      );
    },
  ).toList();

  for (final (file, actual) in actualFiles) {
    try {
      final expected = file.readAsStringSync();

      if (actual != expected) {
        mismatch.add((expected: expected, actual: actual));
      }
    } on PathNotFoundException {
      mismatch.add((expected: null, actual: actual));
    }
  }

  for (final golden in goldens) {
    if (!actualFiles.any((e) => e.$1.path == golden)) {
      missing.add((filePath: golden));
    }
  }

  if (mismatch.isNotEmpty || missing.isNotEmpty) {
    final buffer = StringBuffer();

    if (missing.isNotEmpty) {
      buffer.writeAll(
        missing.map((e) => 'Missing golden: ${e.filePath}\n'),
      );
    }

    if (mismatch.isNotEmpty) {
      buffer.writeAll(
        mismatch.map((e) => 'Mismatch: ${e.actual}\n'),
      );
    }

    throw TestFailure(buffer.toString());
  }
}

String _encodeProducerOutput({
  required File sourceFile,
  required File goldenFile,
  required ({String header, String editedSource}) source,
  required String producerId,
  required Iterable<_Range> ranges,
}) {
  final rangesForKind = <String, List<_Range>>{
    producerId: [...ranges],
  };
  final sourceContent = sourceFile.readAsStringSync();

  final buffer = StringBuffer();
  buffer.writeln('// GENERATED CODE - DO NOT MODIFY BY HAND');
  buffer.writeln('// ignore_for_file: type=lint, type=warning, todo');
  buffer.write(
    _renderOffsetsWithContext(
      rangesForKind: rangesForKind,
      sourceContent: sourceContent,
    ),
  );

  if (source.header.isNotEmpty) {
    buffer.write(source.header.indentWith('// '));
  }

  var content = source.editedSource;
  content = content.replaceAll(
    "part '${p.basenameWithoutExtension(sourceFile.path)}",
    "part '${p.basenameWithoutExtension(goldenFile.path)}",
  );

  buffer.write(content);

  // Format the content using dart_style
  try {
    return DartFormatter(
      languageVersion: DartFormatter.latestLanguageVersion,
    ).format(buffer.toString());
  } catch (err, stack) {
    Zone.current.handleUncaughtError(err, stack);
    return buffer.toString();
  }
}

String _goldenLineLabel({
  required String sourceContent,
  required Iterable<int> offsets,
}) {
  final lineStarts = _computeLineStarts(sourceContent);
  final lineNumbers = offsets.map(
    (offset) => _lineNumberForOffset(
      sourceContent: sourceContent,
      lineStarts: lineStarts,
      offset: offset,
    ),
  );

  if (lineNumbers.isEmpty) {
    return '0';
  }

  return lineNumbers.reduce((a, b) => a < b ? a : b).toString();
}

List<int> _computeLineStarts(String sourceContent) {
  final lineStarts = <int>[0];
  for (var i = 0; i < sourceContent.length; i++) {
    if (sourceContent.codeUnitAt(i) == 0x0A) {
      lineStarts.add(i + 1);
    }
  }
  return lineStarts;
}

int _lineIndexForOffset({
  required String sourceContent,
  required List<int> lineStarts,
  required int offset,
}) {
  final maxOffset = sourceContent.isEmpty ? 0 : sourceContent.length - 1;
  final safeOffset = offset.clamp(0, maxOffset);

  var low = 0;
  var high = lineStarts.length - 1;

  while (low <= high) {
    final mid = (low + high) >> 1;
    final start = lineStarts[mid];
    final isLast = mid == lineStarts.length - 1;
    final nextStart = isLast ? sourceContent.length : lineStarts[mid + 1];

    if (safeOffset < start) {
      high = mid - 1;
    } else if (safeOffset >= nextStart && !isLast) {
      low = mid + 1;
    } else {
      return mid;
    }
  }

  return lineStarts.length - 1;
}

int _lineNumberForOffset({
  required String sourceContent,
  required List<int> lineStarts,
  required int offset,
}) {
  return _lineIndexForOffset(
        sourceContent: sourceContent,
        lineStarts: lineStarts,
        offset: offset,
      ) +
      1;
}

/// Where a producer was applied: the range of a fix's diagnostic, or the
/// cursor of an assist (with a length of 0).
typedef _Range = ({int offset, int length});

/// Marks the start of a range in the "Offsets for" header of goldens.
const _rangeStart = '«';

/// Marks the end of a range in the "Offsets for" header of goldens.
const _rangeEnd = '»';

String _renderOffsetsWithContext({
  required Map<String, List<_Range>> rangesForKind,
  required String sourceContent,
}) {
  if (rangesForKind.isEmpty || sourceContent.isEmpty) {
    return '';
  }

  final lineStarts = _computeLineStarts(sourceContent);

  String lineAt(int index) {
    if (index < 0 || index >= lineStarts.length) return '';

    final start = lineStarts[index];
    final isLast = index == lineStarts.length - 1;
    final end = isLast ? sourceContent.length : lineStarts[index + 1] - 1;

    if (start >= end) return '';
    return sourceContent.substring(start, end);
  }

  int lineIndexOf(int offset) => _lineIndexForOffset(
    sourceContent: sourceContent,
    lineStarts: lineStarts,
    offset: offset,
  );

  final buffer = StringBuffer();

  for (final entry in rangesForKind.entries) {
    final kind = entry.key;
    final ranges = entry.value;
    if (ranges.isEmpty) continue;

    buffer.writeln('// Offsets for "$kind":');

    // The markers of each line, by column. At a same column, the end of a
    // range comes before the start of the next, and an empty range reads
    // as "«»".
    final markersForLine =
        <int, List<({int column, int order, String marker})>>{};
    // The lines a range covers, which are all displayed.
    final rangeLineIndexes = <int>{};

    void addMarker(int offset, int order, String marker) {
      final safeOffset = offset.clamp(0, sourceContent.length);
      final lineIndex = lineIndexOf(safeOffset);
      final column = (safeOffset - lineStarts[lineIndex]).clamp(
        0,
        lineAt(lineIndex).length,
      );
      (markersForLine[lineIndex] ??= []).add((
        column: column,
        order: order,
        marker: marker,
      ));
    }

    for (final range in ranges.toSet()) {
      final end = range.offset + range.length;
      addMarker(range.offset, 1, _rangeStart);
      addMarker(end, range.length == 0 ? 2 : 0, _rangeEnd);

      for (
        var lineIndex = lineIndexOf(range.offset);
        lineIndex <= lineIndexOf(end);
        lineIndex++
      ) {
        rangeLineIndexes.add(lineIndex);
      }
    }

    final sortedLineIndexes = rangeLineIndexes.toList()..sort();
    final displayedBlocks = <({int startLineIndex, int endLineIndex})>[];

    for (final lineIndex in sortedLineIndexes) {
      final currentLine = lineAt(lineIndex);
      if (currentLine.isEmpty) {
        continue;
      }

      final previousLine = lineAt(lineIndex - 1);
      final nextLine = lineAt(lineIndex + 1);

      var startDisplayedLineIndex = lineIndex;
      var endDisplayedLineIndex = lineIndex;

      if (previousLine.isNotEmpty) {
        startDisplayedLineIndex = lineIndex - 1;
      }
      if (nextLine.isNotEmpty) {
        endDisplayedLineIndex = lineIndex + 1;
      }

      if (displayedBlocks.isNotEmpty &&
          startDisplayedLineIndex <= displayedBlocks.last.endLineIndex + 1) {
        final lastBlock = displayedBlocks.removeLast();
        displayedBlocks.add((
          startLineIndex: lastBlock.startLineIndex,
          endLineIndex: endDisplayedLineIndex > lastBlock.endLineIndex
              ? endDisplayedLineIndex
              : lastBlock.endLineIndex,
        ));
      } else {
        displayedBlocks.add((
          startLineIndex: startDisplayedLineIndex,
          endLineIndex: endDisplayedLineIndex,
        ));
      }
    }

    for (final (blockIndex, block) in displayedBlocks.indexed) {
      if (blockIndex > 0) {
        buffer.writeln('//');
      }

      for (
        var displayedLineIndex = block.startLineIndex;
        displayedLineIndex <= block.endLineIndex;
        displayedLineIndex++
      ) {
        final displayedLine = lineAt(displayedLineIndex);
        if (displayedLine.isEmpty) {
          continue;
        }

        final markers = [...?markersForLine[displayedLineIndex]]
          ..sort((a, b) {
            final byColumn = a.column.compareTo(b.column);
            if (byColumn != 0) return byColumn;
            return a.order.compareTo(b.order);
          });

        final markedLineBuffer = StringBuffer();
        var lastPos = 0;
        for (final (:column, order: _, :marker) in markers) {
          markedLineBuffer.write(displayedLine.substring(lastPos, column));
          markedLineBuffer.write(marker);
          lastPos = column;
        }
        markedLineBuffer.write(displayedLine.substring(lastPos));

        buffer.writeln(
          '// ${displayedLineIndex + 1}: ${markedLineBuffer.toString()}',
        );
      }
    }
  }

  return buffer.toString();
}

Future<void> _writeProducerResultToFile(
  Map<({String header, String editedSource}), List<_Range>>
  uniqueSourceOutputs, {
  required File sourceFile,
  required String producerId,
  required String groupName,
}) async {
  final goldens = sourceFile.goldensForFile(id: producerId);
  final sourceContent = sourceFile.readAsStringSync();

  try {
    await Future.wait(
      goldens.map((e) => e.delete()),
    );
  } on PathNotFoundException {
    // Silence not-found errors
  }

  await Future.wait([
    for (final entry in uniqueSourceOutputs.entries)
      Future(() async {
        final lineLabel = _goldenLineLabel(
          sourceContent: sourceContent,
          offsets: entry.value.map((e) => e.offset),
        );
        final outputFile = sourceFile.goldenFile(
          id: producerId,
          groupName: groupName,
          lineLabel: lineLabel,
        );

        await outputFile.create(recursive: true);

        await outputFile.writeAsString(
          _encodeProducerOutput(
            sourceFile: sourceFile,
            source: entry.key,
            goldenFile: outputFile,
            producerId: producerId,
            ranges: entry.value,
          ),
        );
      }),
  ]);
}

Stream<File> _findFilesToAnalyze() {
  return Directory.current
      .list(recursive: true)
      .where((e) => e is File)
      .cast<File>()
      .where(
        (e) {
          switch (e.uri.pathSegments
              .skipWhile((e) => e != 'riverpod_lint_flutter_test')
              .skip(1)
              .toList()) {
            case ['test', _, _, ...]:
              return true;

            case _:
              return false;
          }
        },
      )
      .where(
        (e) {
          return e.path.endsWith('.dart') &&
              !e.path.endsWith('.g.dart') &&
              !e.path.endsWith('.freezed.dart') &&
              !e.path.contains('.assist') &&
              !e.path.contains('.fix') &&
              !e.path.contains('.rule');
        },
      );
}

enum RuleType { lint, warning }

class _PluginRegistry extends PluginRegistry {
  final List<ProducerGenerator> assists = [];
  final List<({Object code, ProducerGenerator generator})> fixes = [];
  final List<(AbstractAnalysisRule, RuleType)> rules = [];

  Iterable<ProducerGenerator> get producers => assists.followedBy(
    fixes.map((e) => e.generator),
  );

  Iterable<String> allIds() {
    final assistIds = assists
        .map((e) => e(context: StubCorrectionProducerContext.instance))
        .map((e) => e.assistKind!.id);
    final fixIds = fixes
        .map(
          (e) => e.generator(context: StubCorrectionProducerContext.instance),
        )
        .map((e) => e.fixKind!.id);
    final ruleIds = rules.map((e) => e.$1.name);

    return assistIds.followedBy(fixIds).followedBy(ruleIds);
  }

  @override
  void registerAssist(ProducerGenerator generator) {
    assists.add(generator);
  }

  @override
  void registerFixForRule(Object code, ProducerGenerator generator) {
    fixes.add((code: code, generator: generator));
  }

  @override
  void registerLintRule(AbstractAnalysisRule rule) {
    rules.add((rule, RuleType.lint));
  }

  @override
  void registerWarningRule(AbstractAnalysisRule rule) {
    rules.add((rule, RuleType.warning));
  }

  @override
  Iterable<AbstractAnalysisRule> enabled(Map<String, RuleConfig> ruleConfigs) {
    return rules.map((e) => e.$1);
  }
}
