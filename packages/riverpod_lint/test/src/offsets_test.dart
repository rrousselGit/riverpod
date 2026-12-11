import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:riverpod_lint/src/offsets.dart';
import 'package:test/test.dart';

void main() {
  group('isOverlappingClassHeading', () {
    // Offsets in a source made of a single class.
    List<int> headingOffsets(String source) {
      final unit = parseString(content: source).unit;
      final $class = unit.declarations.whereType<ClassDeclaration>().single;

      return [
        for (var offset = 0; offset <= source.length; offset++)
          if (isOverlappingClassHeading($class, selectionOffset: offset))
            offset,
      ];
    }

    test('spans from the class keyword to the opening brace', () {
      const source = '@a\nclass A extends B { void c() {} }';
      final start = source.indexOf('class');
      final end = source.indexOf('{') + 1;

      expect(headingOffsets(source), [for (var i = start; i <= end; i++) i]);
    });

    test('spans to the semicolon of a class without a body', () {
      const source = 'class A;';

      expect(headingOffsets(source), [for (var i = 0; i <= 8; i++) i]);
    });
  });
}
