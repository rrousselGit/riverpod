import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:riverpod_lint/src/node.dart';
import 'package:test/test.dart';

ClassDeclaration classOf(String source) {
  final unit = parseString(content: source).unit;
  return unit.declarations.whereType<ClassDeclaration>().single;
}

void main() {
  group('NodeX.findEnclosing', () {
    late MethodDeclaration method;
    late Block body;

    setUp(() {
      final $class = classOf('class A { void a() { print(1); } }');
      method = $class.members.single as MethodDeclaration;
      body = (method.body as BlockFunctionBody).block;
    });

    test('returns the node itself if it has the type', () {
      expect(body.findEnclosing<Block>(), same(body));
    });

    test('returns the closest ancestor with the type', () {
      expect(body.findEnclosing<MethodDeclaration>(), same(method));
      expect(
        body.findEnclosing<ClassDeclaration>(),
        same(method.parent?.parent),
      );
    });

    test('skips the nodes that do not match where', () {
      expect(
        body.findEnclosing<AstNode>(where: (node) => node is ClassDeclaration),
        isA<ClassDeclaration>(),
      );
      expect(body.findEnclosing<Block>(where: (node) => node != body), isNull);
    });

    test('returns null if no ancestor has the type', () {
      expect(body.findEnclosing<EnumDeclaration>(), isNull);
    });
  });

  group('ClassMembers', () {
    test('reads the body of a class with braces', () {
      final $class = classOf('class A { int a = 0; void b() {} }');

      expect($class.members, [
        isA<FieldDeclaration>(),
        isA<MethodDeclaration>(),
      ]);
      expect($class.leftBracket?.lexeme, '{');
      expect($class.rightBracket?.lexeme, '}');
      expect($class.rightBracket?.end, $class.end);
      expect($class.headingEndToken, same($class.leftBracket));
    });

    test('reads a class without a body', () {
      final $class = classOf('class A;');

      expect($class.body, isA<EmptyClassBody>());
      expect($class.members, isEmpty);
      expect($class.leftBracket, isNull);
      expect($class.rightBracket, isNull);
      expect($class.headingEndToken.lexeme, ';');
    });
  });
}
