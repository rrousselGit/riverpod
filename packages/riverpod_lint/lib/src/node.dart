import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/token.dart';

/// The instance creation that [node] is part of, when [node] is the
/// `const` or `new` keyword of the creation, its type, the prefix of its type,
/// or the name of its named constructor.
///
/// Returns null for any other node, such as a type argument of the creation.
InstanceCreationExpression? instanceCreationAt(AstNode? node) {
  var current = node;
  // The `.named` of a named constructor, or the prefix of an imported type
  if (current is SimpleIdentifier || current is ImportPrefixReference) {
    current = current?.parent;
  }
  if (current is NamedType) current = current.parent;
  if (current is ConstructorName) current = current.parent;
  return current is InstanceCreationExpression ? current : null;
}

extension NodeX on AstNode {
  TargetT? findEnclosing<TargetT extends AstNode>({
    bool Function(TargetT node)? where,
  }) {
    for (AstNode? node = this; node != null; node = node.parent) {
      if (node is TargetT && (where == null || where(node))) return node;
    }

    return null;
  }
}

extension ClassMembers on ClassDeclaration {
  List<ClassMember> get members => switch (body) {
    BlockClassBody(:final members) => members,
    EmptyClassBody() => const [],
  };

  Token? get leftBracket => switch (body) {
    BlockClassBody(:final leftBracket) => leftBracket,
    EmptyClassBody() => null,
  };

  Token? get rightBracket => switch (body) {
    BlockClassBody(:final rightBracket) => rightBracket,
    EmptyClassBody() => null,
  };

  Token get headingEndToken => switch (body) {
    BlockClassBody(:final leftBracket) => leftBracket,
    EmptyClassBody(:final endToken) => endToken,
  };
}
