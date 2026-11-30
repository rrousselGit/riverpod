import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/diagnostic/diagnostic.dart';
import 'package:path/path.dart' as p;
import 'package:riverpod_lint/src/lints/prefer_keep_alive_annotation.dart';
import 'package:test/test.dart';

import 'run_rule.dart';

/// The declarations of [_fixturePath] which are expected to be reported.
const _expectedReports = ['first', 'FirstClass'];

/// The declarations of [_fixturePath] which use `ref.keepAlive()` in a way
/// that `@Riverpod(keepAlive: true)` cannot express.
const _expectedNoReports = [
  'alreadyAnnotated',
  'conditional',
  'afterAwait',
  'linkKept',
  'notFirst',
  'insideClosure',
  'NotBuild',
  'notAProvider',
];

final _fixturePath = p.normalize(
  p.absolute('test', 'lints', 'prefer_keep_alive_annotation.dart'),
);

Future<void> main() async {
  late final CompilationUnit unit;
  late final List<Diagnostic> diagnostics;

  setUpAll(() async {
    final result = await runRule(PreferKeepAliveAnnotation(), _fixturePath);
    unit = result.unit.unit;
    diagnostics = result.diagnostics;
  });

  test('reports providers which start with ref.keepAlive()', () {
    expect(
      diagnostics.map((e) => _declarationAt(unit, e.offset)),
      _expectedReports,
    );
  });

  test('does not report a keepAlive which the annotation cannot replace', () {
    final reported = diagnostics
        .map((e) => _declarationAt(unit, e.offset))
        .toSet();

    for (final declaration in _expectedNoReports) {
      expect(reported, isNot(contains(declaration)));
    }
  });
}

/// The name of the top-level declaration of [unit] containing [offset].
String _declarationAt(CompilationUnit unit, int offset) {
  for (final declaration in unit.declarations) {
    if (offset < declaration.offset || offset > declaration.end) continue;

    return switch (declaration) {
      FunctionDeclaration() => declaration.name.lexeme,
      ClassDeclaration() => declaration.namePart.typeName.lexeme,
      _ => declaration.toSource(),
    };
  }

  return 'unknown declaration at $offset';
}
