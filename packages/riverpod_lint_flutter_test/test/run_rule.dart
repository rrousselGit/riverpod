import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/dart/analysis/analysis_context_collection.dart';
import 'package:analyzer/dart/analysis/results.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/diagnostic/diagnostic.dart';
import 'package:analyzer/error/listener.dart';
import 'package:riverpod_analyzer_utils/riverpod_analyzer_utils.dart';

import 'context.dart';
import 'io_utils.dart';
import 'registry.dart';

/// Resolves the file at [path], then runs [rule] against it and returns the
/// diagnostics it emitted.
Future<({ResolvedUnitResult unit, List<Diagnostic> diagnostics})> runRule(
  AbstractAnalysisRule rule,
  String path,
) async {
  final collection = AnalysisContextCollection(
    includedPaths: [path],
    sdkPath: dartSdkPath,
  );
  final session = collection.contextFor(path).currentSession;

  final unit = await session.getResolvedUnit(path) as ResolvedUnitResult;
  final library =
      await session.getResolvedLibrary(path) as ResolvedLibraryResult;

  final previousErrorReporter = errorReporter;
  errorReporter = (_) {};

  try {
    final diagnosticsListener = RecordingDiagnosticListener();
    final registry = Registry();

    rule.reporter = DiagnosticReporter(
      diagnosticsListener,
      unit.libraryFragment.source,
    );
    rule.registerNodeProcessors(
      registry,
      Context.fromResolvedUnitResult(unit, library, diagnosticsListener),
    );

    unit.unit.accept(_InvokeVisitor(registry));

    return (unit: unit, diagnostics: diagnosticsListener.diagnostics);
  } finally {
    errorReporter = previousErrorReporter;
  }
}

class _InvokeVisitor extends GeneralizingAstVisitor<void> {
  _InvokeVisitor(this.registry);

  final Registry registry;

  @override
  void visitNode(AstNode node) {
    super.visitNode(node);

    for (final (_, visitor) in registry.visitors) {
      node.accept(visitor);
    }
  }
}
