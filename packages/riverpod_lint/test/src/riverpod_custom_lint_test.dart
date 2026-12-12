import 'package:analyzer/dart/ast/ast.dart';
import 'package:riverpod_analyzer_utils/riverpod_analyzer_utils.dart';
import 'package:riverpod_lint/src/riverpod_custom_lint.dart';
import 'package:test/test.dart';

import '../analyzer_test_utils.dart';

void main() {
  late ProviderDeclaration provider;
  late ProviderDeclaration privateProvider;

  setUpAll(() async {
    final result = await resolve('''
import 'package:riverpod_annotation/riverpod_annotation.dart';

@riverpod
int myCounter(Ref ref) => 0;

@riverpod
int _myCounter(Ref ref) => 0;
''');
    [provider, privateProvider] = [
      for (final declaration
          in result.unit.declarations.whereType<FunctionDeclaration>())
        declaration.provider!,
    ];
  });

  test('refNameFor is Ref', () {
    expect(refNameFor(provider), 'Ref');
  });

  test('classNameFor capitalizes the name of the provider', () {
    expect(classNameFor(provider), 'MyCounter');
    expect(classNameFor(privateProvider), '_MyCounter');
  });

  test('generatedClassNameFor is the class that riverpod_generator writes', () {
    expect(generatedClassNameFor(provider), r'_$MyCounter');
    expect(generatedClassNameFor(privateProvider), r'_$MyCounter');
  });
}
