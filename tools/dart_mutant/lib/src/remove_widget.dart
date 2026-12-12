// Forked from the "Remove this widget" assist of the Dart analysis server:
// pkg/analysis_server/lib/src/services/correction/dart/flutter_remove_widget.dart
// of https://github.com/dart-lang/sdk, with the helpers it uses from
// pkg/analyzer/lib/src/utilities/extensions/flutter.dart,
// pkg/analyzer_plugin/lib/utilities/range_factory.dart and
// pkg/analysis_server_plugin/lib/edit/correction_utils.dart.
//
// Copyright (c) 2020, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file of the Dart SDK:
// https://github.com/dart-lang/sdk/blob/main/LICENSE
//
// What changed: the edit is returned instead of given to a change builder,
// the bulk fix for `avoid_unnecessary_containers` is left out, and only the
// public API of package:analyzer is used.

import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/token.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/dart/element/element.dart';

/// One edit of the source: the text from [offset] to [end] becomes
/// [replacement].
typedef WidgetRemoval = ({int offset, int end, String replacement});

/// The edit that the "Remove this widget" assist makes for [widgetCreation]
/// in [source], or `null` when the assist is not offered there.
///
/// The widget is replaced by its `children:` (a single child anywhere, more
/// than one in a list), its `child:`, what its `builder:` returns when the
/// builder does not use its first parameter, its `slivers:` or its
/// `sliver:`. A widget with none of these is taken out of the list it is in.
WidgetRemoval? removeWidgetOf(
  InstanceCreationExpression widgetCreation,
  String source,
) {
  if (!_isWidget(widgetCreation.constructorName.element?.enclosingElement)) {
    return null;
  }
  final utils = _Utils(source, widgetCreation);

  if (_argument(widgetCreation, 'children') case final childrenArgument?) {
    final childrenExpression = childrenArgument.argumentExpression;
    if (childrenExpression is ListLiteral &&
        childrenExpression.elements.isNotEmpty) {
      return _removeChildren(
        utils,
        widgetCreation,
        childrenExpression.elements,
      );
    }
  } else if (_argument(widgetCreation, 'child') case final childArgument?) {
    return _removeSingle(
      utils,
      widgetCreation,
      childArgument.argumentExpression,
    );
  } else if (_argument(widgetCreation, 'builder') case final builderArgument?) {
    return _removeBuilder(utils, widgetCreation, builderArgument);
  } else if (_argument(widgetCreation, 'slivers') case final sliversArgument?) {
    final sliversExpression = sliversArgument.argumentExpression;
    if (sliversExpression is ListLiteral &&
        sliversExpression.elements.isNotEmpty) {
      return _removeChildren(utils, widgetCreation, sliversExpression.elements);
    }
  } else if (_argument(widgetCreation, 'sliver') case final sliverArgument?) {
    return _removeSingle(
      utils,
      widgetCreation,
      sliverArgument.argumentExpression,
    );
  } else {
    return _removeSingleWhenInList(widgetCreation);
  }
  return null;
}

WidgetRemoval? _removeBuilder(
  _Utils utils,
  InstanceCreationExpression widgetCreation,
  NamedArgument builderArgument,
) {
  final builderExpression = builderArgument.argumentExpression;
  if (builderExpression is! FunctionExpression) return null;
  final parameterElement = builderExpression
      .parameters
      ?.parameters
      .firstOrNull
      ?.declaredFragment
      ?.element;
  if (parameterElement == null) return null;

  final visitor = _UsageFinder(parameterElement);
  final body = builderExpression.body;
  body.visitChildren(visitor);
  if (visitor.used) return null;

  if (body is BlockFunctionBody) {
    final statements = body.block.statements;
    if (statements.length != 1) return null;
    final statement = statements.first;
    if (statement is! ReturnStatement) return null;
    final expression = statement.expression;
    if (expression == null) return null;
    return _removeSingle(utils, widgetCreation, expression);
  } else if (body is ExpressionFunctionBody) {
    return _removeSingle(utils, widgetCreation, body.expression);
  }
  return null;
}

WidgetRemoval? _removeChildren(
  _Utils utils,
  InstanceCreationExpression widgetCreation,
  List<CollectionElement> childrenExpressions,
) {
  // We can inline the list of our children only into another list.
  final widgetParentNode = widgetCreation.parent;
  if (childrenExpressions.length > 1 && widgetParentNode is! ListLiteral) {
    return null;
  }

  final firstChild = childrenExpressions.first;
  final lastChild = childrenExpressions.last;
  var childText = utils.source.substring(firstChild.offset, lastChild.end);
  final indentOld = utils.getLinePrefix(firstChild.offset);
  final indentNew = utils.getLinePrefix(widgetCreation.offset);
  childText = utils.replaceSourceIndent(
    childText,
    firstChild.offset,
    indentOld,
    indentNew,
  );
  return (
    offset: widgetCreation.offset,
    end: widgetCreation.end,
    replacement: childText,
  );
}

WidgetRemoval _removeSingle(
  _Utils utils,
  InstanceCreationExpression widgetCreation,
  Expression expression,
) {
  var childText = utils.source.substring(expression.offset, expression.end);
  final indentOld = utils.getLinePrefix(expression.offset);
  final indentNew = utils.getLinePrefix(widgetCreation.offset);
  childText = utils.replaceSourceIndent(
    childText,
    expression.offset,
    indentOld,
    indentNew,
  );
  return (
    offset: widgetCreation.offset,
    end: widgetCreation.end,
    replacement: childText,
  );
}

WidgetRemoval? _removeSingleWhenInList(
  InstanceCreationExpression widgetCreation,
) {
  // We can only remove the widget when this widget is in list.
  final widgetParentNode = widgetCreation.parent;
  if (widgetParentNode is! ListLiteral) {
    return null;
  }

  final (offset, end) = _nodeInList(widgetParentNode.elements, widgetCreation);
  return (offset: offset, end: end, replacement: '');
}

/// `range.nodeInList` of package:analyzer_plugin, for the elements of a list
/// literal: the [item] with the comma that separates it from the others.
(int, int) _nodeInList(NodeList<CollectionElement> list, Expression item) {
  if (list.length == 1) {
    final nextToken = item.endToken.next;
    if (nextToken?.type == TokenType.COMMA) {
      return (item.offset, nextToken!.end);
    }
    return (item.offset, item.end);
  }
  final index = list.indexOf(item);
  if (index == 0) {
    // Remove the trailing comma.
    return (item.offset, list[1].offset);
  } else {
    // Remove the leading comma.
    return (list[index - 1].end, item.end);
  }
}

/// The named argument [name] of [creation].
NamedArgument? _argument(InstanceCreationExpression creation, String name) {
  for (final argument in creation.argumentList.arguments) {
    if (argument is NamedArgument && argument.name.lexeme == name) {
      return argument;
    }
  }
  return null;
}

final Uri _uriFramework = Uri.parse(
  'package:flutter/src/widgets/framework.dart',
);

/// Whether [element] is the Flutter class `Widget`, or a subtype.
bool _isWidget(InterfaceElement? element) {
  if (element is! ClassElement) {
    return false;
  }
  if (_isExactlyWidget(element)) {
    return true;
  }
  return element.allSupertypes.any((type) => _isExactlyWidget(type.element));
}

bool _isExactlyWidget(InterfaceElement element) =>
    element is ClassElement &&
    element.name == 'Widget' &&
    element.library.uri == _uriFramework;

class _UsageFinder extends RecursiveAstVisitor<void> {
  _UsageFinder(this.element);

  final Element element;
  bool used = false;

  @override
  void visitSimpleIdentifier(SimpleIdentifier node) {
    if (_writeOrReadElement(node) == element) {
      used = true;
    }
  }

  /// `writeOrReadElement` of package:analyzer, which is not public.
  static Element? _writeOrReadElement(SimpleIdentifier node) {
    final parent = node.parent;
    if (parent is AssignmentExpression && parent.leftHandSide == node) {
      return parent.writeElement;
    }
    if (parent is PostfixExpression && parent.operand == node) {
      return parent.writeElement ?? node.element;
    }
    if (parent is PrefixExpression && parent.operand == node) {
      return parent.writeElement ?? node.element;
    }
    return node.element;
  }
}

/// The parts of `CorrectionUtils` of package:analysis_server_plugin that
/// the assist uses.
class _Utils {
  _Utils(this.source, this._scope)
    : endOfLine = source.contains('\r\n')
          ? '\r\n'
          : source.contains('\r')
          ? '\r'
          : '\n';

  final String source;
  final String endOfLine;

  /// The node whose source is re-indented.
  final AstNode _scope;

  /// Returns the whitespace prefix of the line which contains given [index].
  String getLinePrefix(int index) {
    var lineStart = index;
    while (lineStart > 0) {
      final c = source.codeUnitAt(lineStart - 1);
      if (c == 0xD || c == 0xA) {
        break;
      }
      lineStart--;
    }
    var lineNonWhitespace = lineStart;
    while (lineNonWhitespace < source.length) {
      final c = source.codeUnitAt(lineNonWhitespace);
      if (c != 0x20 && c != 0x9) {
        break;
      }
      lineNonWhitespace++;
    }
    return source.substring(lineStart, lineNonWhitespace);
  }

  /// Returns the [code] that starts at [offset] of the source with its
  /// indentation changed from [oldIndent] to [newIndent], keeping the
  /// indentation of lines relative to each other. The first line and the
  /// lines inside a string literal are left as they are.
  String replaceSourceIndent(
    String code,
    int offset,
    String oldIndent,
    String newIndent,
  ) {
    final sb = StringBuffer();
    final lines = code.split(endOfLine);
    var lineOffset = offset;
    for (var i = 0; i < lines.length; i++) {
      var line = lines[i];
      if (i == lines.length - 1 && line.isEmpty) {
        break;
      }
      if (i != 0 && !_inString(lineOffset)) {
        line =
            '$newIndent${line.startsWith(oldIndent) ? line.substring(oldIndent.length) : line}';
      }
      lineOffset += lines[i].length + endOfLine.length;
      sb.write(line);
      if (i != lines.length - 1) {
        sb.write(endOfLine);
      }
    }
    return sb.toString();
  }

  /// The ranges of the string tokens of [_scope].
  late final List<(int, int)> _strings = [
    for (
      Token? token = _scope.beginToken;
      token != null && token.offset < _scope.end;
      token = token.next
    )
      if (token.type == TokenType.STRING) (token.offset, token.end),
  ];

  bool _inString(int offset) {
    for (final (start, end) in _strings) {
      if (offset > start && offset < end) {
        return true;
      }
    }
    return false;
  }
}
