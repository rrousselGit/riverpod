import 'package:analysis_server_plugin/edit/dart/correction_producer.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/token.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/dart/element/element.dart';
import 'package:analyzer/source/source_range.dart';
import 'package:analyzer_plugin/utilities/assist/assist.dart';
import 'package:analyzer_plugin/utilities/change_builder/change_builder_core.dart';
import 'package:analyzer_plugin/utilities/range_factory.dart';
import 'package:collection/collection.dart';

import '../../imports.dart';
import '../../node.dart';
import '../../offsets.dart';
import 'convert_to_widget_utils.dart';

/// Base class for converting to stateless base widgets
abstract class ConvertToStatelessBaseWidget extends ResolvedCorrectionProducer {
  ConvertToStatelessBaseWidget({required super.context});

  StatelessBaseWidgetType get targetWidget;
  late final statelessBaseType = getStatelessBaseType(exclude: targetWidget);
  late final statefulBaseType = getStatefulBaseType(
    exclude: targetWidget == StatelessBaseWidgetType.statelessWidget
        ? StatefulBaseWidgetType.statefulWidget
        : null,
  );

  @override
  CorrectionApplicability get applicability =>
      CorrectionApplicability.singleLocation;

  @override
  AssistKind get assistKind => AssistKind(
    'convert_to_${targetWidget.name}',
    targetWidget.priority,
    'Convert to ${targetWidget.assistName}',
  );

  @override
  Future<void> compute(ChangeBuilder builder) async {
    final classDeclaration = node.findEnclosing<ClassDeclaration>();
    if (classDeclaration == null) return;
    final extendsClause = classDeclaration.extendsClause;
    if (extendsClause == null) return;

    if (!isOverlappingClassHeading(
      classDeclaration,
      selectionOffset: selectionOffset,
    )) {
      return;
    }

    final type = extendsClause.superclass.type;
    if (type == null) return;

    if (statelessBaseType.isExactlyType(type)) {
      await _convertStatelessToStatelessWidget(builder, extendsClause);
      return;
    }

    if (statefulBaseType.isExactlyType(type)) {
      final isExactlyStatefulWidget = StatefulBaseWidgetType
          .statefulWidget
          .typeChecker
          .isExactlyType(type);

      await _convertStatefulToStatelessWidget(
        builder,
        extendsClause,
        // This adjustment assumes that the priority of the standard "Convert to StatelessWidget" is 30.
        priorityAdjustment: isExactlyStatefulWidget ? -4 : 0,
      );
      return;
    }
  }

  Future<void> _convertStatelessToStatelessWidget(
    ChangeBuilder builder,
    ExtendsClause node,
  ) async {
    await builder.addDartFileEdit(file, (builder) {
      // Change the extended base class
      builder.addSimpleReplacement(
        range.node(node.superclass),
        targetWidget.widgetName(builder),
      );

      final buildMethod = node
          .thisOrAncestorOfType<ClassDeclaration>()
          ?.members
          .whereType<MethodDeclaration>()
          .firstWhereOrNull((element) => element.name.lexeme == 'build');

      if (buildMethod == null) return;
      final buildParams = buildMethod.parameters;

      if (buildParams == null) return;

      switch (targetWidget) {
        case StatelessBaseWidgetType.consumerWidget:
        case StatelessBaseWidgetType.hookConsumerWidget:
          final widgetRef = builder.importWidgetRef();

          // If the build method has not a ref, add it
          if (buildParams.parameters.length == 1) {
            builder.addSimpleInsertion(
              buildParams.parameters.last.end,
              ', $widgetRef ref',
            );
          }
        case StatelessBaseWidgetType.hookWidget:
        case StatelessBaseWidgetType.statelessWidget:
          // If the build method has a ref, remove it
          if (buildParams.parameters.length == 2) {
            builder.addDeletion(
              range.endStart(
                buildParams.parameters.first,
                buildParams.rightParenthesis,
              ),
            );
          }
      }
    });
  }

  Future<void> _convertStatefulToStatelessWidget(
    ChangeBuilder builder,
    ExtendsClause node, {
    required int priorityAdjustment,
  }) async {
    await builder.addDartFileEdit(file, (builder) {
      // Change the extended base class
      builder.addSimpleReplacement(
        range.node(node.superclass),
        targetWidget.widgetName(builder),
      );

      final widgetClass = node.thisOrAncestorOfType<ClassDeclaration>();
      if (widgetClass == null) return;

      // Remove createState method
      final createStateMethod = widgetClass.members
          .whereType<MethodDeclaration>()
          .firstWhereOrNull((element) => element.name.lexeme == 'createState');
      final createStateRange = createStateMethod == null
          ? null
          : range.startOffsetEndOffset(
              createStateMethod.offset - 1,
              createStateMethod.end + 1,
            );
      if (createStateRange != null) builder.addDeletion(createStateRange);

      // Search for the associated State class
      final stateClass = findStateClass(widgetClass);
      if (stateClass == null) return;

      final fieldFinder = _FieldFinder();

      for (final member in stateClass.members) {
        if (member is ConstructorDeclaration) {
          member.accept(fieldFinder);
        }
      }

      final fieldsAssignedInConstructors =
          fieldFinder.fieldsAssignedInConstructors;

      // Prepare nodes to move.
      final nodesToMove = <ClassMember>[];
      final elementsToMove = <Element>{};
      for (final member in stateClass.members) {
        if (member is FieldDeclaration) {
          for (final fieldNode in member.fields.variables) {
            final fieldElement =
                fieldNode.declaredFragment?.element as FieldElement?;
            if (fieldElement == null) continue;
            // Static fields move even when a constructor assigns them, as
            // they are not bound to an instance.
            if (fieldElement.isStatic ||
                !fieldsAssignedInConstructors.contains(fieldElement)) {
              // A declaration with several variables is moved only once.
              if (!nodesToMove.contains(member)) nodesToMove.add(member);
              elementsToMove.add(fieldElement);

              final getter = fieldElement.getter;
              if (getter != null) {
                elementsToMove.add(getter);
              }

              final setter = fieldElement.setter;
              if (setter != null) {
                elementsToMove.add(setter);
              }
            }
          }
        } else if (member is MethodDeclaration) {
          if (!_isDefaultOverride(member)) {
            nodesToMove.add(member);
            elementsToMove.add(member.declaredFragment!.element);
          }
        }
      }

      final deleteRanges = <SourceRange>[
        // Members that do not move, such as constructors, the fields they
        // assign and overrides that only call super, would not compile in
        // the widget.
        for (final member in stateClass.members)
          if (!nodesToMove.contains(member)) range.deletionRange(member),
      ];
      // Static members move with the rest, so references to them through the
      // State class now go through the widget. References in deleted code
      // are left alone, and those between the widget and its State are
      // rewritten in the text that is moved after the State.
      final widgetName = widgetClass.declaredFragment!.element.displayName;
      final outsideRange = SourceRange(
        widgetClass.end,
        stateClass.offset - widgetClass.end,
      );
      final buildParameters = stateClass.members
          .whereType<MethodDeclaration>()
          .firstWhereOrNull((element) => element.name.lexeme == 'build')
          ?.parameters;
      final skippedRanges = [
        ?createStateRange,
        ...deleteRanges,
        // The State heading, annotations included, and the build parameters
        // are replaced as a whole.
        range.startStart(stateClass, stateClass.body),
        if (buildParameters != null) range.node(buildParameters),
      ];
      final staticReferences = _StaticReferenceFinder(
        stateClass.declaredFragment!.element,
      );
      unit.accept(staticReferences);
      final outsideReferences = <SimpleIdentifier>[];
      for (final reference in staticReferences.references) {
        if (outsideRange.contains(reference.offset)) {
          outsideReferences.add(reference);
          continue;
        }
        if (skippedRanges.any((range) => range.contains(reference.offset))) {
          continue;
        }
        builder.addSimpleReplacement(range.node(reference), widgetName);
      }

      for (final node in nodesToMove) {
        final visitor = _ReplacementEditBuilder(
          widgetClass.declaredFragment!.element,
          elementsToMove,
        );
        node.accept(visitor);
        deleteRanges.addAll(visitor.deleteRanges);
      }

      // Move the build method to the widget class
      final buildMethod = stateClass.members
          .whereType<MethodDeclaration>()
          .firstWhereOrNull((element) => element.name.lexeme == 'build');
      if (buildMethod == null) return;

      final source = unit.declaredFragment!.source;
      var outsideLines = source.contents.data.substring(
        outsideRange.offset,
        outsideRange.end,
      );
      for (final reference in outsideReferences.reversed) {
        final offset = reference.offset - outsideRange.offset;
        outsideLines = outsideLines.replaceRange(
          offset,
          offset + reference.length,
          widgetName,
        );
      }
      if (outsideLines.trim().isNotEmpty) {
        builder.addSimpleInsertion(
          stateClass.end,
          '${outsideLines.trimRight()}\n',
        );
      }

      // ignore: prefer_foreach
      for (final range in deleteRanges) {
        builder.addDeletion(range);
      }

      final widgetEnd = switch (widgetClass.body) {
        BlockClassBody(:final rightBracket) => rightBracket,
        EmptyClassBody() => null,
      };
      final stateHeadingEnd = switch (stateClass.body) {
        BlockClassBody(:final leftBracket) => leftBracket,
        EmptyClassBody() => null,
      };

      if (widgetEnd != null && stateHeadingEnd != null) {
        builder.addDeletion(range.startEnd(widgetEnd, stateHeadingEnd));
      }

      final parameterRange = _generateBuildMethodParameterRange(buildMethod);
      if (parameterRange == SourceRange.EMPTY) {
        return;
      }
      switch (targetWidget) {
        case StatelessBaseWidgetType.consumerWidget:
        case StatelessBaseWidgetType.hookConsumerWidget:
          final widgetRef = builder.importWidgetRef();
          builder.addSimpleReplacement(
            parameterRange,
            'BuildContext context, $widgetRef ref',
          );
        case StatelessBaseWidgetType.hookWidget:
        case StatelessBaseWidgetType.statelessWidget:
          builder.addSimpleReplacement(parameterRange, 'BuildContext context');
      }
    });
  }

  SourceRange _generateBuildMethodParameterRange(
    MethodDeclaration buildMethod,
  ) {
    final params = buildMethod.parameters;
    if (params == null) return SourceRange.EMPTY;
    final offset = params.leftParenthesis.end;
    final end = params.rightParenthesis.offset;
    return SourceRange(offset, end - offset);
  }
}

// Original implementation in
// package:analysis_server/lib/src/services/correction/dart/flutter_convert_to_stateless_widget.dart
class _FieldFinder extends RecursiveAstVisitor<void> {
  final fieldsAssignedInConstructors = <FieldElement>{};

  @override
  void visitFieldFormalParameter(FieldFormalParameter node) {
    final element = node.declaredFragment?.element;
    if (element is FieldFormalParameterElement) {
      final field = element.field;
      if (field != null) {
        fieldsAssignedInConstructors.add(field);
      }
    }

    super.visitFieldFormalParameter(node);
  }

  @override
  void visitSimpleIdentifier(SimpleIdentifier node) {
    if (node.parent is ConstructorFieldInitializer) {
      final element = node.element;
      if (element is FieldElement) {
        fieldsAssignedInConstructors.add(element);
      }
    }

    if (node.inSetterContext()) {
      final element = node.writeOrReadElement;
      if (element is PropertyAccessorElement) {
        final field = element.variable;
        if (field is FieldElement) {
          fieldsAssignedInConstructors.add(field);
        }
      }
    }
  }
}

class _ReplacementEditBuilder extends RecursiveAstVisitor<void> {
  _ReplacementEditBuilder(this.widgetClassElement, this.elementsToMove);

  final ClassElement widgetClassElement;
  final Set<Element> elementsToMove;

  List<SourceRange> deleteRanges = [];

  @override
  void visitSimpleIdentifier(SimpleIdentifier node) {
    if (node.inDeclarationContext()) {
      return;
    }
    final element = node.element;
    if (element is ExecutableElement &&
        element.enclosingElement == widgetClassElement &&
        !elementsToMove.contains(element)) {
      final parent = node.parent;
      final (target, operatorEnd) = switch (parent) {
        PrefixedIdentifier() => (parent.prefix, parent.period.end),
        MethodInvocation(:final target?, :final operator?) => (
          target,
          operator.end,
        ),
        PropertyAccess(:final target?) => (target, parent.operator.end),
        _ => (null, null),
      };
      // Only `widget.` and `Widget.` become implicit. Other receivers, such
      // as a parameter typed as the widget, are kept.
      if (target == null || operatorEnd == null || !_isWidget(target)) return;

      if (parent is PrefixedIdentifier) {
        final grandParent = parent.parent;

        if (!node.name.contains(r'$') &&
            grandParent is InterpolationExpression &&
            grandParent.leftBracket.type ==
                TokenType.STRING_INTERPOLATION_EXPRESSION) {
          final offset = grandParent.rightBracket?.offset;

          if (offset != null) {
            deleteRanges.add(SourceRange(offset, 1));
          }
          deleteRanges.add(SourceRange(grandParent.leftBracket.end - 1, 1));
        }
      }
      deleteRanges.add(range.startOffsetEndOffset(target.offset, operatorEnd));
    }
  }

  bool _isWidget(Expression target) {
    final element = switch (target) {
      SimpleIdentifier(:final element) => element,
      PropertyAccess(target: ThisExpression(), :final propertyName) =>
        propertyName.element,
      _ => null,
    };
    if (element == widgetClassElement) return true;
    return element is PropertyAccessorElement &&
        element.name == 'widget' &&
        element.enclosingElement.name == 'State';
  }
}

/// Finds the State class names used to reach its static members, as in
/// `_MyState.value` or `_MyState.method()`.
class _StaticReferenceFinder extends RecursiveAstVisitor<void> {
  _StaticReferenceFinder(this.stateElement);

  final ClassElement stateElement;
  final references = <SimpleIdentifier>[];

  @override
  void visitSimpleIdentifier(SimpleIdentifier node) {
    final parent = node.parent;
    final isTarget =
        (parent is PrefixedIdentifier && parent.prefix == node) ||
        (parent is MethodInvocation && parent.target == node);
    if (isTarget && node.element == stateElement) references.add(node);
  }
}

bool _isDefaultOverride(MethodDeclaration? methodDeclaration) {
  final body = methodDeclaration?.body;
  if (body != null) {
    Expression expression;
    if (body is BlockFunctionBody) {
      final statements = body.block.statements;
      // An empty method is only redundant if it overrides a State method.
      if (statements.isEmpty) {
        return _overridesInheritedMethod(methodDeclaration!);
      }
      if (statements.length > 1) return false;
      final first = statements.first;
      if (first is! ExpressionStatement) return false;
      expression = first.expression;
    } else if (body is ExpressionFunctionBody) {
      expression = body.expression;
    } else {
      return false;
    }
    if (expression is MethodInvocation &&
        expression.target is SuperExpression &&
        methodDeclaration!.name.lexeme == expression.methodName.name &&
        _forwardsParameters(methodDeclaration, expression.argumentList)) {
      return true;
    }
  }
  return false;
}

/// Whether [argumentList] passes the parameters of [methodDeclaration] as they
/// are, in order. Other arguments, such as a cascade, change what super gets.
bool _forwardsParameters(
  MethodDeclaration methodDeclaration,
  ArgumentList argumentList,
) {
  final parameters =
      methodDeclaration.parameters?.parameters ?? const <FormalParameter>[];
  final arguments = argumentList.arguments;
  return arguments.length == parameters.length &&
      arguments.indexed.every(
        (entry) => switch (entry) {
          (final index, SimpleIdentifier(:final element)) =>
            element == parameters[index].declaredFragment?.element,
          _ => false,
        },
      );
}

bool _overridesInheritedMethod(MethodDeclaration methodDeclaration) {
  final element = methodDeclaration.declaredFragment!.element;
  final stateElement = element.enclosingElement! as InterfaceElement;
  return stateElement.lookUpInheritedMethod(
        methodName: methodDeclaration.name.lexeme,
        library: element.library,
      ) !=
      null;
}

// Concrete implementations for each widget type
class ConvertToHookConsumerWidget extends ConvertToStatelessBaseWidget {
  ConvertToHookConsumerWidget({required super.context});

  @override
  StatelessBaseWidgetType get targetWidget =>
      StatelessBaseWidgetType.hookConsumerWidget;
}

class ConvertToHookWidget extends ConvertToStatelessBaseWidget {
  ConvertToHookWidget({required super.context});

  @override
  StatelessBaseWidgetType get targetWidget =>
      StatelessBaseWidgetType.hookWidget;
}

class ConvertToConsumerWidget extends ConvertToStatelessBaseWidget {
  ConvertToConsumerWidget({required super.context});

  @override
  StatelessBaseWidgetType get targetWidget =>
      StatelessBaseWidgetType.consumerWidget;
}

class ConvertToStatelessWidget extends ConvertToStatelessBaseWidget {
  ConvertToStatelessWidget({required super.context});

  @override
  StatelessBaseWidgetType get targetWidget =>
      StatelessBaseWidgetType.statelessWidget;
}
